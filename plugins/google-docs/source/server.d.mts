/** Exact Google Docs tool catalog exposed over MCP. */
export const docsToolCatalog: ReadonlyArray<{
  readonly name: string;
  readonly description: string;
  readonly inputSchema: Readonly<Record<string, unknown>>;
}>;

/** A Google file id, or the id inside a Drive, Docs or Sheets link. */
export function parseGoogleFileId(value: unknown, field?: string): string;

/** Create the Google Docs handler around an injected transport and actor-owned access token. */
export function createDocsToolHandler(input: {
  readonly accessToken: string | undefined;
  readonly fetch?: typeof fetch;
}): (name: string, input: unknown) => Promise<Readonly<Record<string, unknown>>>;

/** A document's structure as plain text with light Markdown marks. */
export function documentToText(body: unknown): string;

/** One inline mark over a span of a line's plain text, in UTF-16 units like Docs indices. */
export interface InlineMarkdownStyle {
  readonly start: number;
  readonly end: number;
  readonly bold?: true;
  readonly italic?: true;
  readonly code?: true;
  readonly link?: string;
}

/** A Markdown line's inline marks as plain text plus styled ranges. */
export function parseInlineMarkdown(source: string): {
  readonly text: string;
  readonly styles: ReadonlyArray<InlineMarkdownStyle>;
};

/** Markdown as Google Docs blocks: headings, lists, tables, fenced code and paragraphs. */
export function markdownToBlocks(markdown: string): ReadonlyArray<
  | {
      readonly kind: "paragraph";
      readonly namedStyleType: string;
      readonly text: string;
      readonly styles: ReadonlyArray<InlineMarkdownStyle>;
      readonly list?: { readonly ordered: boolean; readonly level: number };
      readonly code?: true;
    }
  | {
      readonly kind: "table";
      readonly rows: ReadonlyArray<
        ReadonlyArray<{
          readonly text: string;
          readonly styles: ReadonlyArray<InlineMarkdownStyle>;
        }>
      >;
    }
>;
