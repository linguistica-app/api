import "@typespec/http";
import "./common.tsp";

namespace Linguistica;

using Http;

model LanguagePreference {
    active: boolean;
    level: CEFR;
    learningStatement: string;
}

model Profile {
    name: string;
    bio: string;
    languages: Record<LanguagePreference>;
}

@route("/profile")
interface Profiles {
    @route("/")
    @get read(): Profile;

    @route("/")
    @post create(@body profile: MergePatchCreateOrUpdate<Profile>): OkResponse;

    @route("/")
    @patch update(@body profile: MergePatchUpdate<Profile>): OkResponse;
}