import "@typespec/http";
import "@typespec/json-schema";

namespace Linguistica;

using Http;
using JsonSchema;

@extension("additionalProperties", false)
model QuizQuestionFreeResponseBody {
  type: "free-response";
  expectedResponseLength: "short" | "long";
}

@extension("additionalProperties", false)
model QuizQuestionMultipleChoiceBody {
  type: "multiple-choice";
  options: string[];
}

@extension("additionalProperties", false)
model QuizQuestion {
  context: string | null;
  prompt: string;
  body:
    | QuizQuestionFreeResponseBody
    | QuizQuestionMultipleChoiceBody
    ;
}

@jsonSchema
@extension("additionalProperties", false)
model QuizContent {
  title: string;
  questions: QuizQuestion[];
}

model Quiz {
  @visibility(Lifecycle.Read)
  id: string;

  context: string;
  language: string;
  difficulty: "A1" | "A2" | "B1" | "B2" | "C1" | "C2";
  questionCount: uint32;
  extraInstructions: string | null;
}

@route("/quiz")
interface Quizzes {
  @route("/{id}")
  load(@path id: string): Read<Quiz>;

  @route("/{id}/content")
  content(@path id: string): QuizContent;

  @route("/create")
  create(@body template: Create<Quiz>): Read<Quiz>;
}