import "@typespec/http";
import "./quizzes.tsp";
import "./profile.tsp";

using Http;

@service(#{ title: "Linguistica" })
@useAuth(BearerAuth | ApiKeyAuth<ApiKeyLocation.header, "X-API-Key">)
namespace Linguistica;

@format("unicode-case-folded")
scalar CaseFoldedString extends string;

model Source {
  @visibility(Lifecycle.Read)
  id: string;

  name: string;
  kind: string;
}

model Word {
  value: string;
  normalized: CaseFoldedString;
  language: string;
  meta: {
    pos: string;
    tags: string[];
    gender?: string;
  };
}

model Definition {
  id: string;
  word: Word;
  definition: string;
  source: Source;
}

model Translation {
  id: string;
  a: Word;
  b: Word;
  source: Source;
}

model WordOverview {
  definitions: Definition[];
  translations: Translation[];
  languages: string[];
}

@route("/word")
interface Words {
  @route("/overview")
  overview(@query word: CaseFoldedString): WordOverview;

  @route("/suggestions")
  suggestions(@query limit: uint32 = 10): string[];

  @route("/search")
  search(@query word: CaseFoldedString, @query page: uint32 = 1, @query limit: uint32 = 10, @query fuzzy: boolean = false): string[];

  @route("/history")
  history(@query limit: uint32 = 10): string[];

  @route("/history")
  addHistoryItem(@body word: string): OkResponse;

  @route("/wotd")
  wotd(): string;
}

model SourceDefinition {
  source: Source;
  chunks: string[];
}

@route("/datamanager")
interface DataManager {
  @route("/define-source")
  @post defineSource(@body definition: SourceDefinition): { id: string, missingChunks: string[] };

  @route("/upload-chunk/{sourceId}/{hash}")
  @post uploadChunk(@path sourceId: string, @path hash: string, @body chunk: bytes): OkResponse;

  @route("/refresh-tables")
  @post refreshTables(): OkResponse;
}