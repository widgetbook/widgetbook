## Unreleased

- **FIX**: Use only the class name of widgets with type parameters or a primary constructor, so `coverage` no longer reports them as uncovered and `init` no longer generates invalid stories for them. ([#2105](https://github.com/widgetbook/widgetbook/pull/2105) - by [@codewith-usama](https://github.com/codewith-usama))

## 4.0.0-beta.16

- **BREAKING**: Set minimum SDK version to 3.13.0. ([#2068](https://github.com/widgetbook/widgetbook/pull/2068))
- **FEAT**: Add `material_ui` in `widgetbook init` and use it in the generated config. ([#2070](https://github.com/widgetbook/widgetbook/pull/2070))

## 4.0.0-beta.15

- **FEAT**: Add `cloud project connect` and `cloud project disconnect`, which connect a project to its GitHub repository and disconnect it again. ([#2055](https://github.com/widgetbook/widgetbook/pull/2055))
- **FEAT**: Add `cloud project create`, which creates a project in the workspace of the API key, with `--allow-existing` to succeed when the project already exists. ([#2053](https://github.com/widgetbook/widgetbook/pull/2053))
- **FEAT**: Send the API key of `cloud build push` and `cloud review skip` as a bearer token to the routes of the project, chosen with the new `--project` option or as the only project the key reaches. ([#2052](https://github.com/widgetbook/widgetbook/pull/2052))
- **FEAT**: Show the `--api-url` option of `cloud build push` and `cloud review skip` in their usage. ([#2050](https://github.com/widgetbook/widgetbook/pull/2050))
- **FIX**: Report an invalid `--api-url` of `cloud build push` and `cloud review skip` as a usage error instead of crashing. ([#2051](https://github.com/widgetbook/widgetbook/pull/2051))

## 4.0.0-beta.14

- **FIX**: Migrate to the `platform` package's 3.2 `NativePlatform` API. ([#2033](https://github.com/widgetbook/widgetbook/pull/2033))
- **CHORE**: Align version with `widgetbook` so both packages share `4.0.0-beta.14`.
- **CHORE**: Update the `widgetbook` version installed by `widgetbook init` to `4.0.0-beta.14`.

## 4.0.0-beta.13

- **CHORE**: Align version with `widgetbook` so both packages share `4.0.0-beta.13`.
- **CHORE**: Update the `widgetbook` version installed by `widgetbook init` to `4.0.0-beta.13`.

## 4.0.0-beta.12

- **FEAT**: Add `--allow-existing` to `cloud build push`, which exits successfully instead of failing when a build for the commit already exists. ([#1986](https://github.com/widgetbook/widgetbook/pull/1986))
- **REFACTOR**: Bump `analyzer` to 14.x. ([#1998](https://github.com/widgetbook/widgetbook/pull/1998))
- **CHORE**: Update the `widgetbook` version installed by `widgetbook init` to `4.0.0-beta.12`.

## 4.0.0-beta.11

- **FEAT**: Add `cloud review skip`, which resolves the Widgetbook Review check on pull requests that upload no build. ([#1995](https://github.com/widgetbook/widgetbook/pull/1995))
- **FIX**: Append a missing trailing slash to the `--api-url` value of `cloud build push` and `cloud review skip`, so custom API URLs work without a trailing slash. ([#1976](https://github.com/widgetbook/widgetbook/pull/1976), [#1995](https://github.com/widgetbook/widgetbook/pull/1995))
- **CHORE**: Update the `widgetbook` version installed by `widgetbook init` to `4.0.0-beta.11`.

## 4.0.0-beta.10

- **CHORE**: Align version with `widgetbook` so both packages share `4.0.0-beta.10`.

## 4.0.0-beta.9

- **FEAT**: Upload accessibility guideline violations captured per scenario to Widgetbook Cloud. ([#1954](https://github.com/widgetbook/widgetbook/pull/1954))
- **CHORE**: Update the `widgetbook` version installed by `widgetbook init` to `4.0.0-beta.9`.

## 4.0.0-beta.8

- **CHORE**: Align version with `widgetbook` so both packages share `4.0.0-beta.8`.

## 4.0.0-beta.7

- **FIX**: Update `init` scaffolding and `coverage` component collection to the new constructor tear-off `Meta` API. ([#1931](https://github.com/widgetbook/widgetbook/pull/1931))
- **FIX**: Update the `widgetbook` version installed by `widgetbook init` to `4.0.0-beta.7`.

## 4.0.0-beta.6

- **CHORE**: Align version with `widgetbook` so both packages share `4.0.0-beta.6`.
- **FIX**: Update the `widgetbook` version installed by `widgetbook init` to `4.0.0-beta.6`.

## 4.0.0-beta.5

- **FEAT**: Stream snapshots to Widgetbook Cloud in batches during `cloud build push` to support large builds. ([#1935](https://github.com/widgetbook/widgetbook/pull/1935))

## 4.0.0-beta.4

- **BREAKING**: Set minimum SDK version to 3.11.0. ([#1924](https://github.com/widgetbook/widgetbook/pull/1924))
- **REFACTOR**: Use `analyzer` 13.x. ([#1900](https://github.com/widgetbook/widgetbook/pull/1900), [#1923](https://github.com/widgetbook/widgetbook/pull/1923))
- **REFACTOR**: Use `xml` 7.x. ([#1925](https://github.com/widgetbook/widgetbook/pull/1925))

## 4.0.0-beta.3

- **FIX**: Update widgetbook version in `init` command to match metadata.

## 4.0.0-beta.2

- **FIX**: Update import from `material` to `widgets` in component template. ([#1864](https://github.com/widgetbook/widgetbook/pull/1864))
- **FIX**: Update widgetbook version in `init` command to match metadata.

## 4.0.0-beta.1

- **FEAT**: Support semantics testing. ([#1809](https://github.com/widgetbook/widgetbook/pull/1809))
- **FEAT**: Add `init` command. ([#1777](https://github.com/widgetbook/widgetbook/pull/1777))

## 4.0.0-alpha.1

- **BREAKING**: Support Widgetbook v4 in `cloud build push` command. ([#1638](https://github.com/widgetbook/widgetbook/pull/1638))
- **BREAKING**: Support Widgetbook v4 in `coverage` command. ([#1749](https://github.com/widgetbook/widgetbook/pull/1749))

## 3.15.0

- **BREAKING**: Set minimum SDK version to 3.11.0. ([#1924](https://github.com/widgetbook/widgetbook/pull/1924))
- **REFACTOR**: Use `analyzer` 13.x.
- **REFACTOR**: Use `xml` 7.x.

## 3.14.0

- **REFACTOR**: Use `analyzer` 12.x. ([#1900](https://github.com/widgetbook/widgetbook/pull/1900))

## 3.13.0

- **BREAKING**: Set minimum SDK version to 3.10.0. ([#1803](https://github.com/widgetbook/widgetbook/pull/1839))

## 3.12.0

- **BREAKING**: Set minimum SDK version to 3.9.0. ([#1803](https://github.com/widgetbook/widgetbook/pull/1803))
- **REFACTOR**: Use `analyzer` 10.x. ([#1804](https://github.com/widgetbook/widgetbook/pull/1804))

## 3.11.1

- **REFACTOR**: Allow `analyzer` 9.x. ([#1765](https://github.com/widgetbook/widgetbook/pull/1765))

## 3.11.0

- **BREAKING**: Set minimum SDK version to 3.8.0. ([#1719](https://github.com/widgetbook/widgetbook/pull/1719))

## 3.10.0

- **BREAKING**: Set minimum SDK version to 3.7.0. ([#1541](https://github.com/widgetbook/widgetbook/pull/1541))
- **FEAT**: Add [experimental `coverage` command](https://docs.widgetbook.io/cli/commands/coverage) to check how many of your widgets are covered by Widgetbook use-cases. ([#1304](https://github.com/widgetbook/widgetbook/pull/1304) - by [@Moelfarri](https://github.com/Moelfarri))

## 3.9.0

- **FEAT**: Support `@UseCase.cloudExclude` option. ([#1535](https://github.com/widgetbook/widgetbook/pull/1535))
- **CHORE**: Update license. ([#1529](https://github.com/widgetbook/widgetbook/pull/1529))

## 3.8.2

- **FIX**: Prevent "HEAD" as branch name in `cloud build push` command. ([#1515](https://github.com/widgetbook/widgetbook/pull/1515))

## 3.8.1

- **FIX**: Convert `--no-turbo` to a boolean flag. ([#1511](https://github.com/widgetbook/widgetbook/pull/1511))

## 3.8.0

- **FEAT**: Introduce [Turbo Builds](https://docs.widgetbook.io/cloud/builds/turbo); a new way to speed up pushing builds to Widgetbook Cloud. ([#1502](https://github.com/widgetbook/widgetbook/pull/1502))

## 3.7.0

- **FEAT**: Support Multi Snapshot for knobs. For more information, check our [docs](https://docs.widgetbook.io/cloud/snapshots/multi-snapshot#multi-snapshot-for-knobs). ([#1394](https://github.com/widgetbook/widgetbook/pull/1394))

## 3.6.1

- **REFACTOR**: Improve error logging. ([#1386](https://github.com/widgetbook/widgetbook/pull/1386))

## 3.6.0

- **BREAKING**: Set minimum SDK version to 3.3.0. ([#1349](https://github.com/widgetbook/widgetbook/pull/1349))
- **REFACTOR**: Reduce build drafts payload size by removing `componentDefinitionPath` and `componentImportStatement` props. ([#1368](https://github.com/widgetbook/widgetbook/pull/1368))

## 3.5.0

- **FEAT**: Add support for [GitLab Merged Results Pipelines](https://docs.gitlab.com/ee/ci/pipelines/merged_results_pipelines.html) via the `cloud build push` command. Check [our docs](https://docs.widgetbook.io/cloud/setup/gitlab#gitlab-merged-result-pipelines) for more info. ([#1312](https://github.com/widgetbook/widgetbook/pull/1312))
- **BREAKING**: Remove the deprecated `publish` command. Use [`cloud build push` command](https://docs.widgetbook.io/cli/commands/cloud-build-push) instead. ([#1315](https://github.com/widgetbook/widgetbook/pull/1315))

## 3.4.3

- **FIX**: Convert Windows paths to POSIX paths when uploading files. ([#1294](https://github.com/widgetbook/widgetbook/pull/1294))
- **FIX**: Show an error when no git repository is found. ([#1286](https://github.com/widgetbook/widgetbook/pull/1286))

## 3.4.2

- **FIX**: Provide default values for arguments when running in GitLab CI/CD. ([#1277](https://github.com/widgetbook/widgetbook/pull/1277))

## 3.4.1

- **FIX**: Provide default values for arguments when running in Azure Pipelines. ([#1271](https://github.com/widgetbook/widgetbook/pull/1271))

## 3.4.0

- **FEAT**: Support Multi Snapshot for addons. For more information, check our [docs](https://docs.widgetbook.io/cloud/snapshots/multi-snapshot). ([#1239](https://github.com/widgetbook/widgetbook/pull/1239))

## 3.3.1

- **FIX**: `base href` replacement for older Flutter versions ([#1247](https://github.com/widgetbook/widgetbook/pull/1247))

## 3.3.0

- **REFACTOR**: Speed up the creation of build drafts, by reducing the payload size. ([#1232](https://github.com/widgetbook/widgetbook/pull/1232))

## 3.2.0

- **REFACTOR**: Upload build files directly to storage, bypassing Widgetbook Cloud's server. This enhancement ensures that builds are instantly available on Widgetbook Cloud upon completion of the `cloud build push` command, eliminating the need for additional processing. ([#1229](https://github.com/widgetbook/widgetbook/pull/1229))

## 3.1.1

- **FIX**: Reject builds without use-cases. ([#1213](https://github.com/widgetbook/widgetbook/pull/1213))

## 3.1.0

- **BREAKING**: Set minimum SDK version to 3.0.0. ([#1030](https://github.com/widgetbook/widgetbook/pull/1030))
- **FEAT**: Introduce new `cloud build push` command, and deprecate the old `publish` command. ([#1153](https://github.com/widgetbook/widgetbook/pull/1155))
- **REFACTOR**: Remove reviews feature in favor of the [GitHub app](https://github.com/apps/widgetbook). The `--base-branch` option has no effect anymore. For more info, check our [docs for reviews](https://docs.widgetbook.io/cloud/reviews). ([#1155](https://github.com/widgetbook/widgetbook/pull/1155))

## 3.0.1

- **FIX**: Handle null `navPath` generated by `widgetbook_generator` <= 3.2.0. ([#1011](https://github.com/widgetbook/widgetbook/pull/1011))

## 3.0.0

- Initial version 3 stable release.

## 3.0.0-rc.6

- **FIX**: Send correct use-case name in reviews. ([#998](https://github.com/widgetbook/widgetbook/pull/998))

## 3.0.0-rc.5

- **BREAKING**: Remove `--github-token` & `--pr` options from `publish` command. You can now use our [GitHub App](https://docs.widgetbook.io/cloud/integrating-github) instead. ([#982](https://github.com/widgetbook/widgetbook/pull/982))

## 3.0.0-rc.4

- **BREAKING**: Remove `--git-provider` option from `publish` command. ([#913](https://github.com/widgetbook/widgetbook/pull/913))
- **BREAKING**: Remove `--base-commit` option from `publish` command. ([#936](https://github.com/widgetbook/widgetbook/pull/936))

## 3.0.0-rc.3

- **REFACTOR**: :recycle: improved error handling. [#831](https://github.com/widgetbook/widgetbook/pull/831)

## 3.0.0-rc.2

- **FIX**: Include generated files. ([#761](https://github.com/widgetbook/widgetbook/pull/761))

## 3.0.0-rc.1

- **FEAT**: Add Dart 3 and Flutter 3.10 support. ([#676](https://github.com/widgetbook/widgetbook/pull/676))
- **BREAKING**: Drop Flutter 2 support. ([#676](https://github.com/widgetbook/widgetbook/pull/676))

## 3.0.0-beta.27

- **REFACTOR**: :recycle: removed lint package from projects.
- **REFACTOR**: :recycle: removed package analysis_options files.
- **REFACTOR**: :recycle: warnings.
- **REFACTOR**: :recycle: settings.
- **REFACTOR**: :recycle: git usage.
- **FIX**: use CI's commit environment variables ([#608](https://github.com/widgetbook/widgetbook/issues/608)).
- **FIX**: :bug: use cases not found.
- **FIX**: :bug: skips most recent commit on base ref.
- **FIX**: :bug: identifying merge commits with incorrect keywords.
- **FIX**: :bug: provides wrong `sha` when running on GitHub action pull-requests.
- **FIX**: :bug: directing to incorrect route.
- **FIX**: :bug: upload of properties.
- **FIX**: :bug: fails pipeline when no generator files exist.
- **FIX**: :bug: reads actor and repository including newline.
- **FIX**: :bug: bad revision on git diff.
- **FIX**: 🐛 CLI fails on environments without terminal.
- **FIX**: :bug: HttpClient connects to incorrect endpoint.
- **FIX**: :bug: UseCaseParser contains hard-coded branch name.
- **FIX**: :bug: ambiguous warning for no generator themes.
- **FIX**: :bug: rename cli to widgetbook.
- **FEAT**: :sparkles: log number of use-cases.
- **FEAT**: support for Codemagic.
- **FEAT**: :sparkles: link to review.
- **FEAT**: :sparkles: add `designLink` property.
- **FEAT**: :sparkles: implement ci parser class to parse ci/cd runner information.
- **FEAT**: comment link to review.
- **FEAT**: :sparkles: improve markdown on PR comments.
- **FEAT**: :sparkles: comment link to Build in PR.
- **FEAT**: :sparkles: changed branch and commit argument to optional.
- **FEAT**: :bookmark: publish CLI to pub.dev.
- **DOCS**: :memo: add `pr` and `github-token` args.
- **DOCS**: :bug: change relative links to global links.
- **DOCS**: :memo: add documentation for CLI.

## 3.0.0-beta.26

- **REFACTOR**: :recycle: settings.
- **REFACTOR**: :recycle: git usage.
- **FIX**: :bug: use cases not found.
- **FIX**: :bug: skips most recent commit on base ref.
- **FIX**: :bug: identifying merge commits with incorrect keywords.
- **FIX**: :bug: provides wrong `sha` when running on GitHub action pull-requests.
- **FIX**: :bug: directing to incorrect route.
- **FIX**: :bug: upload of properties.
- **FIX**: :bug: fails pipeline when no generator files exist.
- **FIX**: :bug: reads actor and repository including newline.
- **FIX**: :bug: bad revision on git diff.
- **FIX**: 🐛 CLI fails on environments without terminal.
- **FIX**: :bug: HttpClient connects to incorrect endpoint.
- **FIX**: :bug: UseCaseParser contains hard-coded branch name.
- **FIX**: :bug: ambiguous warning for no generator themes.
- **FIX**: :bug: rename cli to widgetbook.
- **FEAT**: :sparkles: log number of use-cases.
- **FEAT**: support for Codemagic.
- **FEAT**: :sparkles: link to review.
- **FEAT**: :sparkles: add `designLink` property.
- **FEAT**: :sparkles: implement ci parser class to parse ci/cd runner information.
- **FEAT**: comment link to review.
- **FEAT**: :sparkles: improve markdown on PR comments.
- **FEAT**: :sparkles: comment link to Build in PR.
- **FEAT**: :sparkles: changed branch and commit argument to optional.
- **FEAT**: :bookmark: publish CLI to pub.dev.
- **DOCS**: :memo: add `pr` and `github-token` args.
- **DOCS**: :bug: change relative links to global links.
- **DOCS**: :memo: add documentation for CLI.

## 3.0.0-beta.25

- **FEAT**: :sparkles: log number of use-cases.

## 3.0.0-beta.22

- **FEAT**: support for Codemagic. ([a2271e5f](https://github.com/widgetbook/widgetbook/commit/a2271e5f2361855b5046ed5ff946a39559288afc))

## 3.0.0-beta.21

- **FIX**: :bug: skips most recent commit on base ref. ([1e23ec58](https://github.com/widgetbook/widgetbook/commit/1e23ec5868cebb9883e7b9b14da2d8e9db373ab5))

## 3.0.0-beta.20

- **FIX**: :bug: identifying merge commits with incorrect keywords. ([984f1bfb](https://github.com/widgetbook/widgetbook/commit/984f1bfb0c2eb516057056605bdb5210b97e8142))

## 3.0.0-beta.19

- **REFACTOR**: :recycle: settings. ([254ebef6](https://github.com/widgetbook/widgetbook/commit/254ebef6fe38b2d8f3fc847366f4725ab9292ccb))
- **REFACTOR**: :recycle: git usage. ([4f5db511](https://github.com/widgetbook/widgetbook/commit/4f5db511b5a6bb7e07b2ef440ebb97d0d5082048))
- **FIX**: :bug: provides wrong `sha` when running on GitHub action pull-requests. ([2d2cf624](https://github.com/widgetbook/widgetbook/commit/2d2cf624b213c49f3617fcc55872bbeb522f7fce))
- **FIX**: :bug: directing to incorrect route. ([4e610cf8](https://github.com/widgetbook/widgetbook/commit/4e610cf871951f31b813ada05d351a0542b442c6))
- **FIX**: :bug: upload of properties. ([a9996bbd](https://github.com/widgetbook/widgetbook/commit/a9996bbd79f19ddc2fd2601fa5ba7f8a96f8c16f))
- **FIX**: :bug: fails pipeline when no generator files exist. ([65ad1e67](https://github.com/widgetbook/widgetbook/commit/65ad1e67428ab7146c583871b9d58e6d5ed2ef7e))
- **FIX**: :bug: reads actor and repository including newline. ([3bc05624](https://github.com/widgetbook/widgetbook/commit/3bc05624c608a5cbd7abb70cf20fda703110ca53))
- **FIX**: :bug: bad revision on git diff. ([7019e1a9](https://github.com/widgetbook/widgetbook/commit/7019e1a91b09f8d7702f605f9cec8888d6d6e428))
- **FIX**: 🐛 CLI fails on environments without terminal. ([d5101d56](https://github.com/widgetbook/widgetbook/commit/d5101d56140caaa86dae2caa28e13737ce2c7203))
- **FIX**: :bug: HttpClient connects to incorrect endpoint. ([58dd870f](https://github.com/widgetbook/widgetbook/commit/58dd870f42ca7f5b27080ccea64705dbfbb2274c))
- **FIX**: :bug: UseCaseParser contains hard-coded branch name. ([8acf8db4](https://github.com/widgetbook/widgetbook/commit/8acf8db41d9af5c206e92d41adb569bd3b366b61))
- **FIX**: :bug: ambiguous warning for no generator themes. ([fbc56b54](https://github.com/widgetbook/widgetbook/commit/fbc56b547b021448cd72bca839e61f7fb34c20e3))
- **FIX**: :bug: rename cli to widgetbook. ([3819094e](https://github.com/widgetbook/widgetbook/commit/3819094e43a1924677fd74a2ff34651a33b8f222))
- **FEAT**: :sparkles: link to review. ([db2f239a](https://github.com/widgetbook/widgetbook/commit/db2f239ab2792199559de53f0d270cc991e91765))
- **FEAT**: :sparkles: add `designLink` property. ([daad8e9c](https://github.com/widgetbook/widgetbook/commit/daad8e9cbcbdda94f2a6e985d20879e96e19d0b9))
- **FEAT**: :sparkles: implement ci parser class to parse ci/cd runner information. ([fb95a76b](https://github.com/widgetbook/widgetbook/commit/fb95a76b467a1ecfcc410b3ac9b6cb7a4fdac0ad))
- **FEAT**: comment link to review. ([c320a727](https://github.com/widgetbook/widgetbook/commit/c320a7270d6a70f9e706375db9d576997afec374))
- **FEAT**: :sparkles: improve markdown on PR comments. ([0b598639](https://github.com/widgetbook/widgetbook/commit/0b598639d43ccf9957bd1baa8cd3064eb2124b24))
- **FEAT**: :sparkles: comment link to Build in PR. ([9ea0ebf3](https://github.com/widgetbook/widgetbook/commit/9ea0ebf34b2b60f6b3b9cc19da8bc63d4765b333))
- **FEAT**: :sparkles: changed branch and commit argument to optional. ([2c37580c](https://github.com/widgetbook/widgetbook/commit/2c37580cb0abbd2389ce3796388121a9317c0ac3))
- **FEAT**: :bookmark: publish CLI to pub.dev. ([f40a4512](https://github.com/widgetbook/widgetbook/commit/f40a45120cbe401b2593fb2b32d67c630fc289df))
- **DOCS**: :memo: add `pr` and `github-token` args. ([7f600037](https://github.com/widgetbook/widgetbook/commit/7f60003763f2ea966d27f1bebec66f7491fa9718))
- **DOCS**: :bug: change relative links to global links. ([c0b5e408](https://github.com/widgetbook/widgetbook/commit/c0b5e40881f8946f5c76e82825e74971be8d0443))
- **DOCS**: :memo: add documentation for CLI. ([2aeabef9](https://github.com/widgetbook/widgetbook/commit/2aeabef9f05b9d24fd46d0794fae0e7f16ac9ed7))

## 3.0.0-beta.18

- **REFACTOR**: :recycle: settings. ([254ebef6](https://github.com/widgetbook/widgetbook/commit/254ebef6fe38b2d8f3fc847366f4725ab9292ccb))
- **REFACTOR**: :recycle: git usage. ([4f5db511](https://github.com/widgetbook/widgetbook/commit/4f5db511b5a6bb7e07b2ef440ebb97d0d5082048))
- **FIX**: :bug: upload of properties. ([a9996bbd](https://github.com/widgetbook/widgetbook/commit/a9996bbd79f19ddc2fd2601fa5ba7f8a96f8c16f))
- **FIX**: :bug: fails pipeline when no generator files exist. ([65ad1e67](https://github.com/widgetbook/widgetbook/commit/65ad1e67428ab7146c583871b9d58e6d5ed2ef7e))
- **FIX**: :bug: reads actor and repository including newline. ([3bc05624](https://github.com/widgetbook/widgetbook/commit/3bc05624c608a5cbd7abb70cf20fda703110ca53))
- **FIX**: :bug: bad revision on git diff. ([7019e1a9](https://github.com/widgetbook/widgetbook/commit/7019e1a91b09f8d7702f605f9cec8888d6d6e428))
- **FIX**: 🐛 CLI fails on environments without terminal. ([d5101d56](https://github.com/widgetbook/widgetbook/commit/d5101d56140caaa86dae2caa28e13737ce2c7203))
- **FIX**: :bug: HttpClient connects to incorrect endpoint. ([58dd870f](https://github.com/widgetbook/widgetbook/commit/58dd870f42ca7f5b27080ccea64705dbfbb2274c))
- **FIX**: :bug: UseCaseParser contains hard-coded branch name. ([8acf8db4](https://github.com/widgetbook/widgetbook/commit/8acf8db41d9af5c206e92d41adb569bd3b366b61))
- **FIX**: :bug: ambiguous warning for no generator themes. ([fbc56b54](https://github.com/widgetbook/widgetbook/commit/fbc56b547b021448cd72bca839e61f7fb34c20e3))
- **FIX**: :bug: rename cli to widgetbook. ([3819094e](https://github.com/widgetbook/widgetbook/commit/3819094e43a1924677fd74a2ff34651a33b8f222))
- **FEAT**: :sparkles: link to review. ([db2f239a](https://github.com/widgetbook/widgetbook/commit/db2f239ab2792199559de53f0d270cc991e91765))
- **FEAT**: :sparkles: add `designLink` property. ([daad8e9c](https://github.com/widgetbook/widgetbook/commit/daad8e9cbcbdda94f2a6e985d20879e96e19d0b9))
- **FEAT**: :sparkles: implement ci parser class to parse ci/cd runner information. ([fb95a76b](https://github.com/widgetbook/widgetbook/commit/fb95a76b467a1ecfcc410b3ac9b6cb7a4fdac0ad))
- **FEAT**: comment link to review. ([c320a727](https://github.com/widgetbook/widgetbook/commit/c320a7270d6a70f9e706375db9d576997afec374))
- **FEAT**: :sparkles: improve markdown on PR comments. ([0b598639](https://github.com/widgetbook/widgetbook/commit/0b598639d43ccf9957bd1baa8cd3064eb2124b24))
- **FEAT**: :sparkles: comment link to Build in PR. ([9ea0ebf3](https://github.com/widgetbook/widgetbook/commit/9ea0ebf34b2b60f6b3b9cc19da8bc63d4765b333))
- **FEAT**: :sparkles: changed branch and commit argument to optional. ([2c37580c](https://github.com/widgetbook/widgetbook/commit/2c37580cb0abbd2389ce3796388121a9317c0ac3))
- **FEAT**: :bookmark: publish CLI to pub.dev. ([f40a4512](https://github.com/widgetbook/widgetbook/commit/f40a45120cbe401b2593fb2b32d67c630fc289df))
- **DOCS**: :memo: add `pr` and `github-token` args. ([7f600037](https://github.com/widgetbook/widgetbook/commit/7f60003763f2ea966d27f1bebec66f7491fa9718))
- **DOCS**: :bug: change relative links to global links. ([c0b5e408](https://github.com/widgetbook/widgetbook/commit/c0b5e40881f8946f5c76e82825e74971be8d0443))
- **DOCS**: :memo: add documentation for CLI. ([2aeabef9](https://github.com/widgetbook/widgetbook/commit/2aeabef9f05b9d24fd46d0794fae0e7f16ac9ed7))

## 3.0.0-beta.17

- feat: add link to review in GitHub comment

## 3.0.0-beta.16

- fix: upload of locales, devices, themes and text scales

## 3.0.0-beta.15

- fix: `designLink` is not uploaded

## 3.0.0-beta.14

- feat: add upload of `designLink` property
- fix: CLI returns code `>0` when no review information is available

## 3.0.0-beta.13

- feat: add command for `publish`

## 2.0.3-beta.1

- fix(cli): `UseCaseParser` uses `ref` instead of `base` branch
- fix(cli): `HttpClient` connects to incorrect endpoint

## 2.0.2

- fix(cli): `UseCaseParser` contains hard-coded branch name

## 2.0.1

- feat: improve comment link markdown.

## 2.0.0

- docs: add `pr` and `github-token` arguments
- feat: improve comment link markdown
- feat: comment link to Build in PR
- fix: ambiguous warning when no generator files are found
- docs: change relative links to global links.
- feat: change `path`, `branch`, `commit`, and `git-provider` arguments from mandatory to optional.
- fix: change name of executable from `widgetbook-cli` to `widgetbook`.
- Initial version.
