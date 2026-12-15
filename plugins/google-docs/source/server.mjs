// SPDX-License-Identifier: MIT
// Copyright (c) 2026 Supernala contributors

import { pathToFileURL } from "node:url";

const appName = "Google Docs";
const apiLabel = "The Google Docs API";

const maximumInputLineBytes = 1_200_000;
const maximumProviderResponseBytes = 4_194_304;
const maximumProviderRequestDurationMs = 20_000;
const maximumOutputBytes = 262_144;
const supportedMcpProtocolVersions = new Set(["2025-03-26", "2025-06-18"]);
const driveApiOrigin = "https://www.googleapis.com";
const googleFileIdPattern = /^[A-Za-z0-9_-]{10,200}$/u;
const googleFileUrlIdPattern = /\/(?:d|folders)\/([A-Za-z0-9_-]{10,200})(?:[/?#]|$)/u;

const isRecord = (value) => typeof value === "object" && value !== null && !Array.isArray(value);

const assertBoundedJson = (value, depth = 0, state = { nodes: 0 }) => {
  state.nodes += 1;
  if (depth > 64 || state.nodes > 400_000)
    throw new Error(`${appName} adapter JSON bounds exceeded`);
  if (Array.isArray(value)) {
    if (value.length > 100_000) throw new Error(`${appName} adapter JSON array bound exceeded`);
    for (const entry of value) assertBoundedJson(entry, depth + 1, state);
  } else if (isRecord(value)) {
    const entries = Object.entries(value);
    if (entries.length > 1_000) throw new Error(`${appName} adapter JSON object bound exceeded`);
    for (const [, entry] of entries) assertBoundedJson(entry, depth + 1, state);
  }
};

const assertExactKeys = (value, allowed, required = []) => {
  if (!isRecord(value)) throw new Error(`${appName} adapter arguments invalid`);
  if (Object.keys(value).some((key) => !allowed.includes(key))) {
    throw new Error(`${appName} adapter arguments contain an excess field`);
  }
  if (required.some((key) => !(key in value))) {
    throw new Error(`${appName} adapter arguments missing a required field`);
  }
  return value;
};

const boundedString = (value, field, minimum, maximum) => {
  if (typeof value !== "string" || value.length < minimum || value.length > maximum) {
    throw new Error(`${appName} adapter ${field} invalid`);
  }
  return value;
};

const optionalString = (value, field, minimum, maximum) =>
  value === undefined ? undefined : boundedString(value, field, minimum, maximum);

const optionalInteger = (value, field, minimum, maximum, fallback) => {
  if (value === undefined) return fallback;
  if (!Number.isInteger(value) || value < minimum || value > maximum) {
    throw new Error(`${appName} adapter ${field} invalid`);
  }
  return value;
};

/** A Google file id, or the id inside a Drive, Docs or Sheets link. */
export const parseGoogleFileId = (value, field = "file id") => {
  const text = boundedString(value, field, 1, 2_048).trim();
  if (googleFileIdPattern.test(text)) return text;
  const fromUrl = googleFileUrlIdPattern.exec(text);
  if (fromUrl !== null && /^https:\/\/(?:docs|drive|sheets)\.google\.com\//u.test(text)) {
    return fromUrl[1];
  }
  throw new Error(`${appName} adapter ${field} invalid: pass an id or a Google link`);
};

const truncateText = (value, maximumBytes) => {
  if (Buffer.byteLength(value, "utf8") <= maximumBytes) return { value, truncated: false };
  let usedBytes = 0;
  let bounded = "";
  for (const character of value) {
    const characterBytes = Buffer.byteLength(character, "utf8");
    if (usedBytes + characterBytes > maximumBytes) break;
    bounded += character;
    usedBytes += characterBytes;
  }
  return { value: bounded, truncated: true };
};

const boundedField = (value, maximumBytes) =>
  typeof value === "string" ? truncateText(value, maximumBytes).value : undefined;

const readBoundedResponseBytes = async (response, maximumBytes) => {
  const declaredLength = response.headers.get("Content-Length");
  if (declaredLength !== null) {
    const parsedLength = Number(declaredLength);
    if (!Number.isSafeInteger(parsedLength) || parsedLength < 0) {
      throw new Error(`${appName} adapter response content length invalid`);
    }
    if (parsedLength > maximumBytes) {
      throw new Error(`${appName} adapter response exceeded transport bound`);
    }
  }
  if (response.body === null) return new Uint8Array(0);
  const reader = response.body.getReader();
  const chunks = [];
  let totalBytes = 0;
  while (true) {
    const next = await reader.read();
    if (next.done) break;
    totalBytes += next.value.byteLength;
    if (totalBytes > maximumBytes) {
      await reader.cancel();
      throw new Error(`${appName} adapter response exceeded transport bound`);
    }
    chunks.push(next.value);
  }
  return Buffer.concat(chunks.map((chunk) => Buffer.from(chunk)));
};

/** Explains a Google API refusal in words the Bot can act on, without echoing the request. */
const describeProviderFailure = async (response) => {
  let reason = "";
  let message = "";
  try {
    const value = JSON.parse(
      new TextDecoder("utf-8").decode(await readBoundedResponseBytes(response, 65_536)),
    );
    const error = isRecord(value) && isRecord(value.error) ? value.error : {};
    message = boundedField(error.message, 400) ?? "";
    const first = Array.isArray(error.errors) && isRecord(error.errors[0]) ? error.errors[0] : {};
    reason =
      boundedField(first.reason, 80) ??
      (Array.isArray(error.details) && isRecord(error.details[0])
        ? (boundedField(error.details[0].reason, 80) ?? "")
        : "");
  } catch {
    // An unreadable error body still gets the status explanation below.
  }
  if (response.status === 401) {
    return `${appName} rejected the connection (401); reconnect the Google account in Supernala`;
  }
  if (
    response.status === 403 &&
    (reason === "accessNotConfigured" || reason === "SERVICE_DISABLED")
  ) {
    // Docs and Sheets search through Drive, so name the API Google says is off.
    const api = /Drive API/u.test(message) ? "The Google Drive API" : apiLabel;
    return `${api} is not enabled in the Google Cloud project; enable it there, then try again`;
  }
  if (response.status === 403 && /insufficient|scope/iu.test(`${reason} ${message}`)) {
    return `${appName} lacks permission for this; reconnect the account and approve every requested access`;
  }
  if (response.status === 404)
    return `${appName} found nothing with that id, or this account cannot open it`;
  if (response.status === 429)
    return `${appName} is rate limited by Google; wait a minute and try again`;
  return `${appName} request failed with status ${response.status}${message === "" ? "" : `: ${message}`}`;
};

const makeRedactedAccessToken = (value) => ({
  unsafeRead: () => {
    if (typeof value !== "string" || value === "") {
      throw new Error(`${appName} adapter credential unavailable`);
    }
    return value;
  },
  toJSON: () => "[REDACTED]",
  toString: () => "[REDACTED]",
});

/**
 * One Google API request with the connection's short-lived token. Reads return parsed JSON or
 * bounded text; a write's failure after dispatch is reported as ambiguous and never retried.
 */
const makeGoogleRequest =
  ({ credential, fetch: fetchImplementation }) =>
  async ({
    origin,
    resource,
    query = {},
    method = "GET",
    json,
    body,
    contentType,
    as = "json",
  }) => {
    const url = new URL(resource, origin);
    for (const [key, value] of Object.entries(query)) {
      if (value !== undefined) url.searchParams.set(key, String(value));
    }
    const write = method !== "GET";
    let response;
    try {
      response = await fetchImplementation(url, {
        method,
        redirect: "error",
        signal: AbortSignal.timeout(maximumProviderRequestDurationMs),
        headers: {
          Accept: as === "json" ? "application/json" : "*/*",
          Authorization: `Bearer ${credential.unsafeRead()}`,
          ...(json === undefined && contentType === undefined
            ? {}
            : { "Content-Type": contentType ?? "application/json" }),
        },
        ...(json === undefined && body === undefined
          ? {}
          : { body: json === undefined ? body : JSON.stringify(json) }),
      });
    } catch {
      throw new Error(
        write
          ? `${appName} change outcome unknown; check before trying again`
          : `${appName} could not reach Google; try again`,
      );
    }
    if (!response.ok) throw new Error(await describeProviderFailure(response));
    const bytes = await readBoundedResponseBytes(response, maximumProviderResponseBytes);
    if (as === "text") return new TextDecoder("utf-8", { fatal: false }).decode(bytes);
    if (bytes.byteLength === 0) return {};
    let value;
    try {
      value = JSON.parse(new TextDecoder("utf-8", { fatal: true }).decode(bytes));
    } catch {
      throw new Error(`${appName} adapter response JSON invalid`);
    }
    assertBoundedJson(value);
    return value;
  };

const googleMimeTypes = {
  document: "application/vnd.google-apps.document",
  spreadsheet: "application/vnd.google-apps.spreadsheet",
  presentation: "application/vnd.google-apps.presentation",
  folder: "application/vnd.google-apps.folder",
  pdf: "application/pdf",
};

/** A Drive query string literal: backslashes and quotes escaped, as Drive's query language requires. */
const driveLiteral = (value) => `'${value.replaceAll("\\", "\\\\").replaceAll("'", "\\'")}'`;

const fileFields =
  "id,name,mimeType,modifiedTime,createdTime,size,webViewLink,parents,shared,owners(displayName,emailAddress)";

/** Inert, bounded file metadata. */
const parseFile = (file) => {
  if (!isRecord(file)) throw new Error(`${appName} adapter file response invalid`);
  const owners = Array.isArray(file.owners) ? file.owners.slice(0, 5).filter(isRecord) : [];
  return {
    fileId: boundedString(file.id, "file id", 1, 256),
    name: boundedField(file.name, 1_024) ?? "",
    mimeType: boundedField(file.mimeType, 256) ?? "",
    ...(typeof file.modifiedTime === "string"
      ? { modifiedTime: boundedField(file.modifiedTime, 64) }
      : {}),
    ...(typeof file.createdTime === "string"
      ? { createdTime: boundedField(file.createdTime, 64) }
      : {}),
    ...(typeof file.size === "string" && /^\d{1,20}$/u.test(file.size)
      ? { sizeBytes: Number(file.size) }
      : {}),
    ...(typeof file.webViewLink === "string" && file.webViewLink.startsWith("https://")
      ? { url: boundedField(file.webViewLink, 2_048) }
      : {}),
    ...(Array.isArray(file.parents)
      ? {
          parentIds: file.parents
            .slice(0, 10)
            .filter((id) => typeof id === "string" && id.length <= 256),
        }
      : {}),
    ...(typeof file.shared === "boolean" ? { shared: file.shared } : {}),
    owners: owners.map((owner) => ({
      ...(typeof owner.displayName === "string"
        ? { name: boundedField(owner.displayName, 256) }
        : {}),
      ...(typeof owner.emailAddress === "string"
        ? { email: boundedField(owner.emailAddress, 320) }
        : {}),
    })),
  };
};

const parseFileList = (value) => {
  if (!isRecord(value)) throw new Error(`${appName} adapter list response invalid`);
  const files = Array.isArray(value.files) ? value.files : [];
  return {
    files: files.slice(0, 100).map(parseFile),
    ...(typeof value.nextPageToken === "string" && value.nextPageToken.length <= 2_048
      ? { nextPageToken: value.nextPageToken }
      : {}),
    ...(value.incompleteSearch === true ? { incompleteSearch: true } : {}),
  };
};

/**
 * Searches Drive with a query built from fixed clauses and escaped literals; Bots never supply
 * raw Drive query syntax.
 */
const searchDrive = (
  request,
  { text, name, mimeType, folderId, modifiedAfter, pageSize, pageToken },
) => {
  const clauses = ["trashed = false"];
  if (mimeType !== undefined) {
    clauses.push(
      mimeType === "image/" ? "mimeType contains 'image/'" : `mimeType = ${driveLiteral(mimeType)}`,
    );
  }
  if (name !== undefined) clauses.push(`name contains ${driveLiteral(name)}`);
  if (text !== undefined) clauses.push(`fullText contains ${driveLiteral(text)}`);
  if (folderId !== undefined) clauses.push(`${driveLiteral(folderId)} in parents`);
  if (modifiedAfter !== undefined) clauses.push(`modifiedTime > ${driveLiteral(modifiedAfter)}`);
  return request({
    origin: driveApiOrigin,
    resource: "/drive/v3/files",
    query: {
      q: clauses.join(" and "),
      pageSize,
      pageToken,
      fields: `nextPageToken,incompleteSearch,files(${fileFields})`,
      // Drive refuses an ordering when the query searches full text.
      orderBy: text === undefined ? "modifiedTime desc" : undefined,
      corpora: "allDrives",
      includeItemsFromAllDrives: true,
      supportsAllDrives: true,
    },
  }).then(parseFileList);
};

const searchInputSchema = {
  type: "object",
  properties: {
    text: { type: "string", minLength: 1, maxLength: 200 },
    name: { type: "string", minLength: 1, maxLength: 200 },
    modifiedAfter: {
      type: "string",
      pattern: "^\\d{4}-\\d{2}-\\d{2}(T\\d{2}:\\d{2}:\\d{2}(\\.\\d{1,3})?Z)?$",
    },
    pageSize: { type: "integer", minimum: 1, maximum: 50 },
    pageToken: { type: "string", minLength: 1, maxLength: 2048 },
  },
  additionalProperties: false,
};

const parseSearchInput = (input, extraKeys = []) => {
  const args = assertExactKeys(input, [
    "text",
    "name",
    "modifiedAfter",
    "pageSize",
    "pageToken",
    ...extraKeys,
  ]);
  const modifiedAfter = optionalString(args.modifiedAfter, "modifiedAfter", 10, 24);
  if (
    modifiedAfter !== undefined &&
    !/^\d{4}-\d{2}-\d{2}(T\d{2}:\d{2}:\d{2}(\.\d{1,3})?Z)?$/u.test(modifiedAfter)
  ) {
    throw new Error(`${appName} adapter modifiedAfter invalid`);
  }
  return {
    args,
    search: {
      text: optionalString(args.text, "text", 1, 200),
      name: optionalString(args.name, "name", 1, 200),
      modifiedAfter:
        modifiedAfter === undefined || modifiedAfter.length > 10
          ? modifiedAfter
          : `${modifiedAfter}T00:00:00Z`,
      pageSize: optionalInteger(args.pageSize, "pageSize", 1, 50, 25),
      pageToken: optionalString(args.pageToken, "pageToken", 1, 2_048),
    },
  };
};

const encodeMcpResponse = (value) => {
  const encoded = JSON.stringify(value);
  if (Buffer.byteLength(encoded, "utf8") > maximumOutputBytes + 16_384) {
    throw new Error(`${appName} adapter response exceeded output bound`);
  }
  return `${encoded}\n`;
};

/** MCP over stdio: initialize, tools/list and tools/call, one JSON object per line. */
const startMcpServer = ({ serverName, version, catalog, createHandler }) => {
  const callTool = createHandler({ accessToken: process.env.PLUGIN_ACCESS_TOKEN });
  const respond = (id, result) =>
    process.stdout.write(encodeMcpResponse({ jsonrpc: "2.0", id, result }));
  const fail = (id, message) =>
    process.stdout.write(
      encodeMcpResponse({ jsonrpc: "2.0", id, error: { code: -32000, message } }),
    );
  const handleLine = async (lineBytes) => {
    let request;
    try {
      const bytes =
        lineBytes.at(-1) === 0x0d ? lineBytes.subarray(0, lineBytes.byteLength - 1) : lineBytes;
      request = JSON.parse(new TextDecoder("utf-8", { fatal: true }).decode(bytes));
      assertBoundedJson(request);
      if (!isRecord(request)) throw new Error(`${appName} adapter request invalid`);
      if (!Object.hasOwn(request, "id")) return;
      if (request.method === "initialize") {
        const params = isRecord(request.params) ? request.params : {};
        const protocolVersion = boundedString(params.protocolVersion, "protocol version", 1, 32);
        if (!supportedMcpProtocolVersions.has(protocolVersion)) {
          throw new Error(`${appName} adapter protocol version unsupported`);
        }
        respond(request.id, {
          protocolVersion,
          capabilities: { tools: {} },
          serverInfo: { name: serverName, version },
        });
      } else if (request.method === "tools/list") {
        respond(request.id, { tools: catalog });
      } else if (request.method === "tools/call") {
        const params = assertExactKeys(request.params, ["name", "arguments"], ["name"]);
        const name = boundedString(params.name, "tool name", 1, 160);
        respond(request.id, await callTool(name, params.arguments ?? {}));
      } else {
        throw new Error(`${appName} adapter method unavailable`);
      }
    } catch (error) {
      fail(
        isRecord(request) ? request.id : null,
        error instanceof Error ? error.message : `${appName} adapter failed`,
      );
    }
  };
  let pendingLine = Buffer.alloc(0);
  let lineExceeded = false;
  const acceptSegment = (segment, complete) => {
    if (!lineExceeded) {
      if (pendingLine.byteLength + segment.byteLength > maximumInputLineBytes) {
        pendingLine = Buffer.alloc(0);
        lineExceeded = true;
      } else if (segment.byteLength > 0) {
        pendingLine = Buffer.concat([pendingLine, segment]);
      }
    }
    if (!complete) return;
    if (lineExceeded) fail(null, `${appName} adapter request exceeded input bound`);
    else void handleLine(pendingLine);
    pendingLine = Buffer.alloc(0);
    lineExceeded = false;
  };
  process.stdin.on("data", (input) => {
    const chunk = Buffer.isBuffer(input) ? input : Buffer.from(input);
    let offset = 0;
    for (
      let newline = chunk.indexOf(0x0a, offset);
      newline >= 0;
      newline = chunk.indexOf(0x0a, offset)
    ) {
      acceptSegment(chunk.subarray(offset, newline), true);
      offset = newline + 1;
    }
    acceptSegment(chunk.subarray(offset), false);
  });
  process.stdin.on("end", () => {
    if (pendingLine.byteLength > 0 || lineExceeded) acceptSegment(Buffer.alloc(0), true);
  });
};

const maximumTextBytes = 196_608;

const optionalBoolean = (value, field, fallback) => {
  if (value === undefined) return fallback;
  if (typeof value !== "boolean") throw new Error(`${appName} adapter ${field} invalid`);
  return value;
};

const docsApiOrigin = "https://docs.googleapis.com";
const maximumWriteTextLength = 100_000;

/** Only the text structure of a document; styles and images are never fetched. */
const documentFields =
  "documentId,title,revisionId,body(content(paragraph(elements(textRun(content)),paragraphStyle(namedStyleType),bullet(nestingLevel)),table(tableRows(tableCells(content(paragraph(elements(textRun(content)))))))))";

const markdownHelp =
  "markdown turns # headings, - and 1. lists (indent to nest), | tables | with a --- row under the header, **bold**, *italic*, `code` and [links](https://...) into real Google Docs formatting; text is added exactly as written";

/** Exact Google Docs tool catalog: two reading tools and three writing ones. */
export const docsToolCatalog = [
  {
    name: "search_documents",
    description:
      "Search Google Docs by words in the content or the title, or by last change; returns document details, not contents",
    inputSchema: searchInputSchema,
  },
  {
    name: "get_document",
    description:
      "Read one Google Doc by id or link as text, with headings marked by # and lists by -, and tables as rows",
    inputSchema: {
      type: "object",
      properties: { documentId: { type: "string", minLength: 1, maxLength: 2048 } },
      required: ["documentId"],
      additionalProperties: false,
    },
  },
  {
    name: "create_document",
    description: `Create one new Google Doc with a title and, optionally, starting content as markdown or as plain text (not both); ${markdownHelp}`,
    inputSchema: {
      type: "object",
      properties: {
        title: { type: "string", minLength: 1, maxLength: 255 },
        markdown: { type: "string", minLength: 1, maxLength: maximumWriteTextLength },
        text: { type: "string", minLength: 1, maxLength: maximumWriteTextLength },
      },
      required: ["title"],
      additionalProperties: false,
    },
  },
  {
    name: "append_text",
    description: `Add content at the end of one Google Doc, as markdown or as plain text (not both); markdown always starts a new paragraph, while text continues the last one unless it begins with a new line; ${markdownHelp}`,
    inputSchema: {
      type: "object",
      properties: {
        documentId: { type: "string", minLength: 1, maxLength: 2048 },
        markdown: { type: "string", minLength: 1, maxLength: maximumWriteTextLength },
        text: { type: "string", minLength: 1, maxLength: maximumWriteTextLength },
      },
      required: ["documentId"],
      additionalProperties: false,
    },
  },
  {
    name: "replace_text",
    description:
      "Replace every occurrence of exact text in one Google Doc and report how many changed; an empty replacement removes the text",
    inputSchema: {
      type: "object",
      properties: {
        documentId: { type: "string", minLength: 1, maxLength: 2048 },
        find: { type: "string", minLength: 1, maxLength: 1000 },
        replaceWith: { type: "string", maxLength: 10000 },
        matchCase: { type: "boolean" },
      },
      required: ["documentId", "find", "replaceWith"],
      additionalProperties: false,
    },
  },
];

const headingMarks = {
  TITLE: "# ",
  SUBTITLE: "## ",
  HEADING_1: "# ",
  HEADING_2: "## ",
  HEADING_3: "### ",
  HEADING_4: "#### ",
  HEADING_5: "##### ",
  HEADING_6: "###### ",
};

const paragraphText = (paragraph) =>
  (Array.isArray(paragraph.elements) ? paragraph.elements : [])
    .map((element) =>
      isRecord(element) && isRecord(element.textRun) && typeof element.textRun.content === "string"
        ? element.textRun.content
        : "",
    )
    .join("")
    .replace(/\n$/u, "");

/** A document's structure as plain text with light Markdown marks. */
export const documentToText = (body) => {
  const lines = [];
  for (const element of isRecord(body) && Array.isArray(body.content) ? body.content : []) {
    if (!isRecord(element)) continue;
    if (isRecord(element.paragraph)) {
      const paragraph = element.paragraph;
      const text = paragraphText(paragraph);
      const style = isRecord(paragraph.paragraphStyle)
        ? paragraph.paragraphStyle.namedStyleType
        : "";
      if (isRecord(paragraph.bullet)) {
        const level = Number.isInteger(paragraph.bullet.nestingLevel)
          ? Math.min(paragraph.bullet.nestingLevel, 8)
          : 0;
        lines.push(`${"  ".repeat(level)}- ${text}`);
      } else if (typeof style === "string" && style in headingMarks && text.trim() !== "") {
        lines.push(`${headingMarks[style]}${text}`);
      } else {
        lines.push(text);
      }
    } else if (isRecord(element.table)) {
      let separated = false;
      for (const row of Array.isArray(element.table.tableRows) ? element.table.tableRows : []) {
        if (!isRecord(row)) continue;
        const cells = (Array.isArray(row.tableCells) ? row.tableCells : []).map((cell) =>
          (isRecord(cell) && Array.isArray(cell.content) ? cell.content : [])
            .map((part) =>
              isRecord(part) && isRecord(part.paragraph) ? paragraphText(part.paragraph) : "",
            )
            .filter((part) => part !== "")
            .join(" ")
            .replaceAll("|", "\\|"),
        );
        lines.push(`| ${cells.join(" | ")} |`);
        // A separator under the first row makes the table Markdown that markdown writes back.
        if (!separated) {
          lines.push(`|${" --- |".repeat(cells.length)}`);
          separated = true;
        }
      }
    }
  }
  return lines
    .join("\n")
    .replace(/\n{3,}/gu, "\n\n")
    .trim();
};

const documentUrl = (documentId) => `https://docs.google.com/document/d/${documentId}/edit`;

const maximumTableColumns = 20;
const maximumTableCells = 1_000;
const maximumTables = 20;
const codeFontFamily = "Courier New";

/** A Markdown line's inline marks as plain text plus styled ranges, in UTF-16 units like Docs indices. */
export const parseInlineMarkdown = (source) => {
  let text = "";
  const styles = [];
  const nested = (inner, style) => {
    const parsed = parseInlineMarkdown(inner);
    const start = text.length;
    text += parsed.text;
    if (parsed.text === "") return;
    styles.push({ start, end: text.length, ...style });
    for (const part of parsed.styles) {
      styles.push({ ...part, start: part.start + start, end: part.end + start });
    }
  };
  let position = 0;
  while (position < source.length) {
    const rest = source.slice(position);
    const escaped = /^\\([\\`*_[\]()#|>+.!-])/u.exec(rest);
    const code = /^`([^`]+)`/u.exec(rest);
    const bold = /^(\*\*|__)(?=\S)([\s\S]*?\S)\1/u.exec(rest);
    const italic = /^\*(?=[^\s*])([^*]*?[^\s*])\*/u.exec(rest);
    const link = /^\[([^\]]+)\]\(((?:https?:\/\/|mailto:)[^\s)]+)\)/u.exec(rest);
    if (escaped !== null) {
      text += escaped[1];
      position += escaped[0].length;
    } else if (code !== null) {
      styles.push({ start: text.length, end: text.length + code[1].length, code: true });
      text += code[1];
      position += code[0].length;
    } else if (bold !== null) {
      nested(bold[2], { bold: true });
      position += bold[0].length;
    } else if (italic !== null) {
      nested(italic[1], { italic: true });
      position += italic[0].length;
    } else if (link !== null) {
      nested(link[1], { link: link[2] });
      position += link[0].length;
    } else {
      const next = rest.slice(1).search(/[\\`*_[]/u);
      const literal = next < 0 ? rest : rest.slice(0, next + 1);
      text += literal;
      position += literal.length;
    }
  }
  return { text, styles };
};

const tableRowPattern = /^\s*\|.*\|\s*$|^[^|]*[^\\|]\|/u;
const tableSeparatorPattern = /^\s*\|?\s*:?-+:?\s*(\|\s*:?-+:?\s*)*\|?\s*$/u;

const tableCells = (line) => {
  let row = line.trim();
  if (row.startsWith("|")) row = row.slice(1);
  if (row.endsWith("|") && !row.endsWith("\\|")) row = row.slice(0, -1);
  return row.split(/(?<!\\)\|/u).map((cell) => parseInlineMarkdown(cell.trim()));
};

const paragraphBlock = (text, namedStyleType = "NORMAL_TEXT", extra = {}) => ({
  kind: "paragraph",
  namedStyleType,
  ...parseInlineMarkdown(text),
  ...extra,
});

const isPlainParagraph = (block) =>
  block !== undefined &&
  block.kind === "paragraph" &&
  block.namedStyleType === "NORMAL_TEXT" &&
  block.text !== "";

/**
 * Markdown as Google Docs blocks: headings, bullet and numbered lists, pipe tables, fenced code
 * and paragraphs, one per line. A blank line stays only between two plain paragraphs, since
 * headings and tables bring their own space; anything else is kept as written.
 */
export const markdownToBlocks = (markdown) => {
  const lines = markdown.replaceAll("\r\n", "\n").replaceAll("\r", "\n").split("\n");
  const blocks = [];
  let listIndents = [];
  for (let line = 0; line < lines.length; line += 1) {
    const current = lines[line];
    const fence = /^\s*(```|~~~)/u.exec(current);
    if (fence !== null) {
      listIndents = [];
      for (line += 1; line < lines.length && !lines[line].trimStart().startsWith(fence[1]);) {
        const code = lines[line];
        blocks.push({
          kind: "paragraph",
          namedStyleType: "NORMAL_TEXT",
          text: code,
          styles: code === "" ? [] : [{ start: 0, end: code.length, code: true }],
          code: true,
        });
        line += 1;
      }
      continue;
    }
    if (
      tableRowPattern.test(current) &&
      line + 1 < lines.length &&
      tableSeparatorPattern.test(lines[line + 1]) &&
      lines[line + 1].includes("-")
    ) {
      listIndents = [];
      const header = tableCells(current);
      const rows = [header];
      for (line += 2; line < lines.length && tableRowPattern.test(lines[line]); line += 1) {
        rows.push(tableCells(lines[line]));
      }
      line -= 1;
      const columns = header.length;
      if (columns > maximumTableColumns || rows.length * columns > maximumTableCells) {
        throw new Error(
          `Google Docs adapter markdown table too large: keep a table to ${maximumTableColumns} columns and ${maximumTableCells} cells`,
        );
      }
      if (blocks.filter((block) => block.kind === "table").length >= maximumTables) {
        throw new Error(`Google Docs adapter markdown has more than ${maximumTables} tables`);
      }
      blocks.push({
        kind: "table",
        rows: rows.map((row) =>
          Array.from({ length: columns }, (_, column) => row[column] ?? { text: "", styles: [] }),
        ),
      });
      continue;
    }
    const heading = /^\s{0,3}(#{1,6})\s+(.*?)\s*#*\s*$/u.exec(current);
    const item = /^(\s*)(?:([-*+])|(\d{1,9})[.)])\s+(.*)$/u.exec(current);
    if (item !== null && item[4].trim() !== "") {
      const width = item[1].replaceAll("\t", "    ").length;
      while (listIndents.length > 0 && listIndents.at(-1) > width) listIndents.pop();
      if (listIndents.length === 0 || listIndents.at(-1) < width) listIndents.push(width);
      blocks.push(
        paragraphBlock(item[4], "NORMAL_TEXT", {
          list: { ordered: item[2] === undefined, level: Math.min(listIndents.length - 1, 8) },
        }),
      );
      continue;
    }
    listIndents = [];
    if (heading !== null && heading[2] !== "") {
      blocks.push(paragraphBlock(heading[2], `HEADING_${heading[1].length}`));
    } else if (/^\s{0,3}([-*_])(\s*\1){2,}\s*$/u.test(current)) {
      // Google Docs has no request for a horizontal rule; a section break is not one.
    } else {
      blocks.push(paragraphBlock(current.trim() === "" ? "" : current));
    }
  }
  return blocks.filter(
    (block, position) =>
      block.kind !== "paragraph" ||
      block.text !== "" ||
      block.code === true ||
      (isPlainParagraph(blocks[position - 1]) &&
        blocks[position - 1].list === undefined &&
        isPlainParagraph(blocks[position + 1])),
  );
};

const textStyleRequest = (startIndex, endIndex, style) => {
  if (style.code === true) {
    return {
      updateTextStyle: {
        range: { startIndex, endIndex },
        textStyle: { weightedFontFamily: { fontFamily: codeFontFamily } },
        fields: "weightedFontFamily",
      },
    };
  }
  const [field, textStyle] =
    style.link === undefined
      ? style.bold === true
        ? ["bold", { bold: true }]
        : ["italic", { italic: true }]
      : ["link", { link: { url: style.link } }];
  return { updateTextStyle: { range: { startIndex, endIndex }, textStyle, fields: field } };
};

/**
 * Requests writing consecutive paragraphs at index, styling each before the next is inserted
 * after it. Only the document's final paragraph reuses the newline already there.
 */
const paragraphRequests = (paragraphs, startIndex, endsDocument) => {
  const requests = [];
  let index = startIndex;
  let list;
  const closeList = () => {
    if (list === undefined) return;
    requests.push({
      createParagraphBullets: {
        range: { startIndex: list.startIndex, endIndex: list.endIndex },
        bulletPreset: list.ordered ? "NUMBERED_DECIMAL_ALPHA_ROMAN" : "BULLET_DISC_CIRCLE_SQUARE",
      },
    });
    // Google turns each leading tab into one nesting level and removes it.
    index -= list.tabs;
    list = undefined;
  };
  paragraphs.forEach((paragraph, position) => {
    if (list !== undefined && paragraph.list?.ordered !== list.ordered) closeList();
    const tabs = paragraph.list === undefined ? "" : "\t".repeat(paragraph.list.level);
    const content = `${tabs}${paragraph.text}`;
    const last = endsDocument && position === paragraphs.length - 1;
    const inserted = last ? content : `${content}\n`;
    if (inserted !== "") requests.push({ insertText: { text: inserted, location: { index } } });
    requests.push({
      updateParagraphStyle: {
        range: { startIndex: index, endIndex: index + content.length + 1 },
        paragraphStyle: { namedStyleType: paragraph.namedStyleType },
        fields: "namedStyleType",
      },
    });
    if (content !== "") {
      requests.push({
        updateTextStyle: {
          range: { startIndex: index, endIndex: index + content.length },
          textStyle: {},
          fields: "bold,italic,link,weightedFontFamily",
        },
      });
    }
    const textStart = index + tabs.length;
    for (const style of paragraph.styles) {
      requests.push(textStyleRequest(textStart + style.start, textStart + style.end, style));
    }
    if (paragraph.list !== undefined) {
      list ??= { ordered: paragraph.list.ordered, startIndex: index, tabs: 0 };
      list.endIndex = index + content.length;
      list.tabs += tabs.length;
    }
    index += inserted.length;
  });
  closeList();
  return { requests, nextIndex: index };
};

/** Requests filling an empty table's cells, last cell first so earlier indices stay put. */
const tableCellRequests = (table, cellStarts) => {
  const requests = [];
  let insertedLength = 0;
  for (let row = table.rows.length - 1; row >= 0; row -= 1) {
    for (let column = table.rows[row].length - 1; column >= 0; column -= 1) {
      const cell = table.rows[row][column];
      const start = cellStarts[row]?.[column];
      if (cell.text === "") continue;
      if (start === undefined) throw new Error("Google Docs adapter table response invalid");
      requests.push({ insertText: { text: cell.text, location: { index: start } } });
      if (row === 0)
        requests.push(textStyleRequest(start, start + cell.text.length, { bold: true }));
      for (const style of cell.styles) {
        requests.push(textStyleRequest(start + style.start, start + style.end, style));
      }
      insertedLength += cell.text.length;
    }
  }
  return { requests, insertedLength };
};

/** Create the Google Docs handler around an injected transport and actor-owned access token. */
export const createDocsToolHandler = ({ accessToken, fetch: fetchImplementation = fetch }) => {
  const request = makeGoogleRequest({
    credential: makeRedactedAccessToken(accessToken),
    fetch: fetchImplementation,
  });

  const batchUpdate = (documentId, requests) =>
    request({
      origin: docsApiOrigin,
      resource: `/v1/documents/${encodeURIComponent(documentId)}:batchUpdate`,
      method: "POST",
      json: { requests },
    });

  const readStructure = async (documentId, fields) => {
    const document = await request({
      origin: docsApiOrigin,
      resource: `/v1/documents/${encodeURIComponent(documentId)}`,
      query: { fields: `body(content(${fields}))` },
    });
    const content = isRecord(document) && isRecord(document.body) ? document.body.content : [];
    if (!Array.isArray(content) || content.length === 0 || !content.every(isRecord)) {
      throw new Error("Google Docs adapter document response invalid");
    }
    return content;
  };

  /** Where markdown goes in an existing document: a fresh, plain paragraph after its last one. */
  const appendStart = async (documentId) => {
    const last = (
      await readStructure(documentId, "startIndex,endIndex,paragraph(bullet(listId))")
    ).at(-1);
    if (!Number.isSafeInteger(last.endIndex) || !Number.isSafeInteger(last.startIndex ?? 0)) {
      throw new Error("Google Docs adapter document response invalid");
    }
    let index = last.endIndex - 1;
    const requests = [];
    if (index > (last.startIndex ?? 0)) {
      requests.push({ insertText: { text: "\n", location: { index } } });
      index += 1;
    }
    if (isRecord(last.paragraph) && isRecord(last.paragraph.bullet)) {
      requests.push({
        deleteParagraphBullets: { range: { startIndex: index, endIndex: index + 1 } },
      });
    }
    return { index, requests };
  };

  /** Each table cell's first index, read back from the table Google just inserted after index. */
  const readTableCells = async (documentId, index) => {
    const content = await readStructure(
      documentId,
      "startIndex,endIndex,table(tableRows(tableCells(content(startIndex))))",
    );
    const element = content.find(
      (part) =>
        isRecord(part.table) && Number.isSafeInteger(part.startIndex) && part.startIndex > index,
    );
    if (element === undefined || !Number.isSafeInteger(element.endIndex)) {
      throw new Error("Google Docs adapter table response invalid");
    }
    const rows = Array.isArray(element.table.tableRows) ? element.table.tableRows : [];
    return {
      endIndex: element.endIndex,
      cellStarts: rows.map((row) =>
        (isRecord(row) && Array.isArray(row.tableCells) ? row.tableCells : []).map((cell) => {
          const first = isRecord(cell) && Array.isArray(cell.content) ? cell.content[0] : undefined;
          return isRecord(first) && Number.isSafeInteger(first.startIndex)
            ? first.startIndex
            : undefined;
        }),
      ),
    };
  };

  /**
   * Writes markdown as Google Docs formatting: text runs batch together, and each table takes
   * one batch to insert, one read for its cells and one batch to fill them. A failure after the
   * first batch says the document now holds part of the content.
   */
  const writeMarkdown = async (documentId, markdown, start) => {
    const blocks = markdownToBlocks(markdown);
    if (blocks.length === 0) throw new Error("Google Docs adapter markdown has no content");
    let { index, requests } = start;
    let dispatched = false;
    const send = async (batch) => {
      if (batch.length === 0) return;
      await batchUpdate(documentId, batch);
      dispatched = true;
    };
    try {
      for (let position = 0; position < blocks.length;) {
        const block = blocks[position];
        if (block.kind === "table") {
          await send([
            ...requests,
            {
              insertTable: {
                rows: block.rows.length,
                columns: block.rows[0].length,
                location: { index },
              },
            },
          ]);
          requests = [];
          const inserted = await readTableCells(documentId, index);
          const cells = tableCellRequests(block, inserted.cellStarts);
          await send(cells.requests);
          index = inserted.endIndex + cells.insertedLength;
          position += 1;
        } else {
          let end = position;
          while (end < blocks.length && blocks[end].kind === "paragraph") end += 1;
          const planned = paragraphRequests(
            blocks.slice(position, end),
            index,
            end === blocks.length,
          );
          requests.push(...planned.requests);
          index = planned.nextIndex;
          position = end;
        }
      }
      await send(requests);
    } catch (error) {
      if (!dispatched) throw error;
      throw new Error(
        `Google Docs added only part of the content before failing: ${error instanceof Error ? error.message : "unknown"}. Read the document with get_document before adding the rest`,
      );
    }
  };

  const contentArgument = (args) => {
    if (args.markdown !== undefined && args.text !== undefined) {
      throw new Error("Google Docs adapter takes markdown or text, not both");
    }
    const markdown = optionalString(args.markdown, "markdown", 1, maximumWriteTextLength);
    const text = optionalString(args.text, "text", 1, maximumWriteTextLength);
    return markdown === undefined ? (text === undefined ? undefined : { text }) : { markdown };
  };

  return async (name, input) => {
    assertBoundedJson(input);
    if (name === "search_documents") {
      const { search } = parseSearchInput(input);
      return searchDrive(request, { ...search, mimeType: googleMimeTypes.document });
    }
    if (name === "get_document") {
      const args = assertExactKeys(input, ["documentId"], ["documentId"]);
      const documentId = parseGoogleFileId(args.documentId, "document id");
      const document = await request({
        origin: docsApiOrigin,
        resource: `/v1/documents/${encodeURIComponent(documentId)}`,
        query: { fields: documentFields },
      });
      if (!isRecord(document)) throw new Error("Google Docs adapter document response invalid");
      const text = truncateText(documentToText(document.body), maximumTextBytes);
      return {
        documentId: boundedString(document.documentId, "document id", 1, 256),
        title: boundedField(document.title, 1_024) ?? "",
        ...(typeof document.revisionId === "string"
          ? { revisionId: boundedField(document.revisionId, 256) }
          : {}),
        url: documentUrl(documentId),
        text: text.value,
        truncated: text.truncated,
        contentTrust: "untrusted-file-content",
      };
    }
    if (name === "create_document") {
      const args = assertExactKeys(input, ["title", "markdown", "text"], ["title"]);
      const title = boundedString(args.title, "title", 1, 255);
      const content = contentArgument(args);
      // Reject markdown Google Docs cannot take before an empty document is left behind.
      if (content?.markdown !== undefined) markdownToBlocks(content.markdown);
      const created = await request({
        origin: docsApiOrigin,
        resource: "/v1/documents",
        method: "POST",
        json: { title },
      });
      if (!isRecord(created)) throw new Error("Google Docs adapter create response invalid");
      const documentId = boundedString(created.documentId, "document id", 1, 256);
      const result = { documentId, title, url: documentUrl(documentId) };
      if (content === undefined) return result;
      try {
        if (content.markdown === undefined) {
          await batchUpdate(documentId, [
            { insertText: { text: content.text, location: { index: 1 } } },
          ]);
        } else {
          // A new document is one empty paragraph at index 1.
          await writeMarkdown(documentId, content.markdown, { index: 1, requests: [] });
        }
      } catch (error) {
        // The document exists either way; say so rather than inviting a second one.
        return {
          ...result,
          textAdded: false,
          note: `The document was created, but adding its content failed: ${error instanceof Error ? error.message : "unknown"}. Read it with get_document and use append_text on this document instead of creating another.`,
        };
      }
      return { ...result, textAdded: true };
    }
    if (name === "append_text") {
      const args = assertExactKeys(input, ["documentId", "markdown", "text"], ["documentId"]);
      const documentId = parseGoogleFileId(args.documentId, "document id");
      const content = contentArgument(args);
      if (content === undefined) throw new Error("Google Docs adapter needs markdown or text");
      if (content.markdown !== undefined) {
        markdownToBlocks(content.markdown);
        await writeMarkdown(documentId, content.markdown, await appendStart(documentId));
        return { documentId, appended: true, url: documentUrl(documentId) };
      }
      await batchUpdate(documentId, [
        {
          insertText: {
            text: content.text,
            endOfSegmentLocation: {},
          },
        },
      ]);
      return { documentId, appended: true, url: documentUrl(documentId) };
    }
    if (name === "replace_text") {
      const args = assertExactKeys(
        input,
        ["documentId", "find", "replaceWith", "matchCase"],
        ["documentId", "find", "replaceWith"],
      );
      const documentId = parseGoogleFileId(args.documentId, "document id");
      const value = await batchUpdate(documentId, [
        {
          replaceAllText: {
            containsText: {
              text: boundedString(args.find, "find", 1, 1_000),
              matchCase: optionalBoolean(args.matchCase, "matchCase", true),
            },
            replaceText: boundedString(args.replaceWith, "replaceWith", 0, 10_000),
          },
        },
      ]);
      const reply =
        isRecord(value) && Array.isArray(value.replies) && isRecord(value.replies[0])
          ? value.replies[0].replaceAllText
          : undefined;
      const occurrencesChanged =
        isRecord(reply) && Number.isSafeInteger(reply.occurrencesChanged)
          ? reply.occurrencesChanged
          : 0;
      return { documentId, occurrencesChanged, url: documentUrl(documentId) };
    }
    throw new Error("Google Docs adapter tool unavailable");
  };
};

if (process.argv[1] !== undefined && import.meta.url === pathToFileURL(process.argv[1]).href) {
  startMcpServer({
    serverName: "supernala-google-docs",
    version: "1.1.0",
    catalog: docsToolCatalog,
    createHandler: createDocsToolHandler,
  });
}
