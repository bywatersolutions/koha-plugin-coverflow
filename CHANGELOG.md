# Changelog

Notable changes to the Koha CoverFlow plugin, for librarians, administrators,
and contributors. The format is based on [Keep a Changelog][keep-a-changelog].

Versions are listed by **release date, newest first**. Dates are GitHub publication
dates in UTC, not commit dates. Historical entries were reconstructed from release
records, tagged source trees, and published KPZ packages. Version headings link to
comparisons of the exact source trees; package changes absent from a tag are noted
explicitly. Build-only, documentation-only, and identical-source releases are
identified. Original tag names are preserved, including numbering irregularities;
see [Historical notes](#historical-notes).

[Releases][releases] · [Unreleased](#unreleased) · [2.7](#270---2026-12-01) ·
[2.6](#269---2026-12-01) · [2.5](#259---2025-08-18) ·
[2.4](#2447---2021-06-10) · [Earlier releases](#232---2016-11-29)

## [Unreleased]

### Added

- This changelog, documenting the published release history and historical version labels.

## [2.7.0] - 2026-12-01

### Added

- An animated SVG loading indicator, reserved space, and a fade-in for coverflow contents.
- Image-load tracking before Flipster initialization, including already loaded images and an eight-second image-wait timeout after report HTML has loaded.

### Known issues

- The tagged and distributed `opacuserjs.tt` contains malformed JavaScript in `loadCoverflow` (`}, 10000);` and extra closing delimiters). The initialization script fails to parse, so the new loading behavior cannot run as shipped. See the [release source][loader-source].
- The [attached KPZ][2.7.0-package] identifies its plugin version as `2.6.6`, although the release tag and filename are `2.7.0`.

## [2.6.9] - 2026-12-01

### Added

- Opt-in lazy loading per coverflow mapping (`lazy: true`): request and initialize the widget when its container approaches the viewport, with immediate loading when `IntersectionObserver` is unavailable.

### Changed

- Serialize Flipster options as JSON, preserving configured types instead of converting every value to a JavaScript string.
- Update the configuration page to Koha's current breadcrumbs, main container, and administration sidebar.

### Fixed

- Scope cover-image load/error handlers to the coverflow being initialized.

## [2.6.8] - 2026-11-30

### Added

- Optional embedding and caching of local cover thumbnails, reducing individual `opac-image.pl` requests. Embedded thumbnails are cached for one day when Koha's cache is active; the option respects `OPACLocalCoverImages` and falls back when a local cover is unavailable.

### Changed

- Raise the declared minimum Koha version to **26.05**.

### Fixed

- Add Koha's CSP nonce, when available, to the plugin's inline OPAC JavaScript and stylesheet.
- Allow CI to fall back to the `main` testing image when a newly released Koha image is not yet available.

## [2.6.7] - 2026-09-11

CI-only release; plugin source is unchanged from the release tagged `v2.2.6`.

### Changed

- Run CI on pull requests targeting `main` and change scheduled runs to twice monthly.

## [2.2.6] - 2026-08-07

Published with the tag `v2.2.6` after 2.6.5; the plugin source identifies itself as `2.6.6`.

### Added

- Syndetics cover images, using Koha's `SyndeticsClientCode` and report columns `isbn`, `upc`, and/or `oclc`; normalize OCLC identifiers for Syndetics requests.
- A configuration warning when Syndetics is selected without a client code.

### Changed

- Modernize CI and release actions, use the `ktd` wrapper and matching Koha images, and add scheduled workflow keepalive commits.

### Fixed

- Replace failed or one-pixel cover images with the configured missing-cover image.
- Prevent selecting both Coce and Syndetics in the configuration interface.

## [2.6.5] - 2026-07-08

### Changed

- Remove MARC punctuation from displayed coverflow titles using Koha's template filter.

## [2.6.4] - 2026-04-06

### Changed

- Raise the declared minimum Koha version to **25.05**.

### Fixed

- Simplify carousel button SVG labels to use their `<title>` elements without shared title IDs.

## [2.6.3] - 2026-04-06

### Fixed

- Correct SVG `aria-labelledby` references for the carousel's previous and next buttons.

## [2.6.2] - 2026-03-11

Published from the same commit as 2.6.1; no source changes. A KPZ package is attached to this release.

## [2.6.1] - 2026-03-11

### Changed

- Refine accessible labels for cover links and Coce images; include the author only when supplied and use empty alt text for images inside already labelled cover links.

### Fixed

- HTML-escape titles, labels, and coverflow image/link attributes when rendering report results.

## [2.6.0] - 2025-08-18

CI-only release; plugin source is unchanged from 2.5.9.

### Changed

- Remove the legacy dependency-installation step from CI.

## [2.5.9] - 2025-08-18

### Changed

- Include the report's author field in cover and missing-cover alternative text.
- Adapt CI to Docker Compose v2 and the updated koha-testing-docker container names.

### Fixed

- Remove the unsupported extra argument from `KOHA.coce.getURL`.

## [2.5.8] - 2024-07-31

### Added

- Alternative text for local and Amazon cover images and missing-cover placeholders.

## [2.5.7] - 2024-07-01

Published from the same commit as `V2.5.6.1`; no source changes. A KPZ package is attached to this release.

## [2.5.6.1] - 2024-07-01

CI-only release. The original tag uses an uppercase `V`: `V2.5.6.1`.

### Fixed

- Update the GitHub Actions push trigger to the repository's `main` branch.

## [2.5.6] - 2024-06-26

Published from the same commit as 2.5.5; no source changes.

## [2.5.5] - 2024-06-26

### Changed

- Update CI's Koha branch, testing image, and koha-testing-docker references from `master` to `main`.

### Fixed

- Submit configuration changes using POST with Koha's CSRF token.
- Correct indentation of Flipster options in the README's YAML examples.

## [2.5.4] - 2023-05-03

Documentation-only release.

### Added

- A documented SQL example for populating a coverflow from a Koha list.

### Removed

- The obsolete `UseKohaPlugins` system-preference step from installation instructions.

## [2.5.3] - 2022-05-09

### Fixed

- Use the newer report-execution API only on Koha **21.11.05 and later**, retaining the older call for earlier versions.

## [2.5.2] - 2022-05-06

### Fixed

- Import `dt_from_string` explicitly to prevent plugin upgrade failures.

## [2.5.1] - 2022-05-05

### Changed

- Document the GitHub Actions release process and add Mojo::JWT to CI setup for older Koha versions.

### Fixed

- Adapt report execution to Koha's hash-reference API introduced by bug 26669, while retaining the legacy call for older versions.
- Update the local-cover SQL example to query `cover_images` instead of `biblioimages`.

## [2.5.0] - 2021-12-13

### Changed

- Move testing and KPZ release builds from Travis CI to GitHub Actions, with module-load tests across Koha development, stable, and oldstable branches.

### Fixed

- Import `execute_query` explicitly for report execution.
- Correct YAML indentation in the configuration page's Flipster example.

## [2.4.47] - 2021-06-10

### Changed

- Render report HTML with Template Toolkit directly and pass Coce preferences explicitly, removing the controller's CGI-based template workaround.

### Fixed

- Select `YAML::XS` on Koha 20.12 and later when loading configuration and upgrade mappings, retaining `YAML` for older versions.

## [2.4.46] - 2021-06-10

### Added

- SQL examples for recent acquisitions and local covers directly on the configuration page.

## [2.4.45] - 2021-06-10

### Added

- Configuration-page guidance for the report's `localcover` column.

### Changed

- Update the build dependency `hosted-git-info` from 2.5.0 to 2.8.9.

## [2.4.44] - 2021-05-09

### Changed

- Update the build dependency `y18n` from 3.2.1 to 3.2.2.

## [2.4.43] - 2021-03-29

Package version metadata only; plugin source is unchanged from 2.4.42.

## [2.4.42] - 2020-12-30

### Changed

- Update the build dependency `ini` from 1.3.5 to 1.3.7.

### Fixed

- Quote selectors in the configuration-page YAML example and explain why `#` must be quoted.

## [2.4.41] - 2020-12-10

Package version metadata only; plugin source is unchanged from 2.4.40.

## [2.4.40] - 2020-11-20

### Changed

- Revise the configuration-page mapping example so report IDs match the explanatory text.

## [2.4.39] - 2020-11-19

### Added

- YAML syntax highlighting, line numbers, and linting in the mapping editor.

### Changed

- Raise the declared minimum Koha version to **19.05**.
- Reorganize setup and troubleshooting documentation.

## [2.4.38] - 2020-11-18

### Changed

- Document quoted YAML ID selectors, class selectors, and mapping examples.

### Fixed

- Build valid query strings for parameterized reports and read all `sql_params` values in the API controller.
- Declare string items in the API schema for SQL parameters.

## [2.4.37] - 2020-09-09

Documentation-only release.

### Changed

- Update setup documentation for OPAC hooks and API routes, replacing obsolete `OpacUserJS` and Apache alias instructions.

## [2.4.36] - 2020-08-25

Documentation-only release.

### Added

- Troubleshooting instructions for restarting Plack and checking report and static API routes.

## [2.4.35] - 2020-06-12

### Fixed

- Remove the stray period introduced in v2.4.34 that broke the plugin's Perl syntax.

## [2.4.34] - 2020-06-11

### Fixed

- Parse the saved YAML mapping before regenerating JavaScript during an upgrade.

### Known issues

- A stray period in the same change breaks the plugin's Perl syntax; corrected in [2.4.35][2.4.35].

## [2.4.33] - 2020-05-14

### Added

- Static-route generation in the build task and an example GitLab release pipeline.

### Changed

- Serve report HTML and bundled assets through Koha plugin API/static routes under `/api/v1/contrib/coverflow/`.
- Generate JavaScript with Template Toolkit directly and regenerate it during upgrades.
- Update build dependencies, including `extend` to 3.0.2, `sshpk` to 1.16.1, and `stringstream` to 0.0.6.

### Removed

- The standalone `coverflow.pl` CGI script and the old Bower source/demo tree.

## [2.4.29] - 2019-06-18

### Fixed

- Wrap the injected OPAC JavaScript in `<script>` tags.

## [2.4.28] - 2019-06-18

### Changed

- Inject JavaScript and CSS through Koha OPAC plugin hooks, with generated JavaScript stored as plugin data.
- Remove the plugin's legacy snippets from `OpacUserJS` and `OPACUserCSS` during upgrades.

### Fixed

- Handle empty mappings and unset optional configuration values.

## [2.4.27] - 2019-04-18

### Fixed

- Suppress subroutine redefinition warnings in the bundled CSS and JavaScript minifiers.

## [2.4.26] - 2019-04-18

### Changed

- Add suppression for subroutine redefinition warnings in the main plugin module.

## [2.4.25] - 2018-12-03

### Changed

- Raise the declared minimum Koha version to **18.11**.

### Fixed

- Use `Koha::Reports` to retrieve saved reports on Koha 18.11 and later, avoiding a missing-subroutine error.

## [2.4.24] - 2018-10-04

### Changed

- Bundle CSS/JavaScript minifiers and Template Toolkit minification filters under the plugin's own library directory, and load them from the configured plugin paths.

## [2.4.23] - 2018-07-16

### Fixed

- Include the staged JavaScript minifier directory in the generated KPZ archive.

## [2.4.22] - 2018-07-12

### Fixed

- Copy the bundled JavaScript minifier directory into the build staging directory.

## [2.4.21] - 2018-06-07

### Fixed

- Define the build date used when stamping plugin metadata into KPZ packages.

## [2.4.19] - 2018-06-07

### Added

- Keep records without ISBNs or local covers in the carousel, using the configured placeholder image.

### Changed

- Document how to find the plugin in Manage plugins and revise build/release scripts.

### Fixed

- Update the default missing-cover image URL.

## [2.4.13] - 2018-06-06

### Changed

- Rename the internal report method to `run_report`, so the plugin is no longer listed as a report plugin.

### Fixed

- Correct the clause order in the README SQL example.

## [2.4.12] - 2018-06-06

Build-only release.

### Changed

- Simplify the package build command to a single line; no runtime source changes.

## [2.4.11] - 2018-06-06

### Changed

- Reorganize the configuration page and expand mapping and Flipster-option instructions.
- Revise shell-command quoting in the package build task.

## [2.4.8] - 2018-05-31

### Changed

- Introduce build-time substitution of the plugin update date.

## [2.4.7] - 2018-05-24

Documentation-only release.

### Added

- SQL and configuration examples for recent acquisitions, local covers, and reports with branch parameters.

### Changed

- Document experimental Coce support.

## [2.4.6] - 2018-03-02

### Added

- Experimental Coce cover-image support using Koha's configured Coce host and providers.

## [2.4.5] - 2018-01-31

### Added

- Pass parameters from each widget mapping to its saved SQL report using the `params` list.

## [2.4.4] - 2018-01-08

### Fixed

- Resolve plugin modules and templates using the configured Koha plugin directory.

## [2.4.3] - 2017-12-01

### Added

- Automated build, version increment, and release scripts for Travis CI.

### Changed

- Document the available Flipster display styles.

## [2.4.1] - 2017-06-15

### Fixed

- Display local covers even when a record has no ISBN.

## [2.4.0] - 2016-12-14

### Added

- Configuration options to limit cover image height and title display width, in pixels.

### Changed

- Load Amazon cover images over HTTPS.

### Fixed

- Correct and expand the mapping example on the configuration page.

## [2.3.2] - 2016-11-29

### Added

- Build and release instructions.

### Fixed

- Correct the custom-placeholder JavaScript expression and pass the configured image to JavaScript generation. The [distributed KPZ][2.3.2-package] also includes the [missing argument declaration][custom-image-followup], added after tagging.

## [2.3.1] - 2016-11-28

### Changed

- Add the missing `gulp-replace` build dependency.

### Fixed

- Remove the unused `Koha::Caches` dependency that caused errors on some Koha versions.

## [2.3] - 2016-11-23

### Added

- Options to link cover images to catalogue records and optionally display titles below linked images.
- A configurable placeholder image URL.
- Local cover support through a `localcover` column in the source report.

## [2.2.1] - 2016-08-16

### Added

- Gulp tasks to build KPZ packages, inject the package version, and publish GitHub releases.

### Fixed

- Use `.koha-coverflow img` when checking for missing cover images in the [distributed KPZ][2.2.1-package]. The package includes a [follow-up correction][selector-followup] absent from the tag.

## [2.2.0] - 2016-08-08

### Changed

- Update bundled jQuery Flipster to 1.1.2 and load its assets from the Bower package layout.
- Use the `koha-coverflow` wrapper class and place titles below the cover images.

## [2.1] - 2016-03-31

### Changed

- Expand installation instructions for Apache 2.4 and memcached.

### Fixed

- Correct UTF-8 output in coverflows and configuration pages.

## [2.0] - 2015-11-24

### Added

- Installation and OPAC setup documentation.

### Changed

- Replace CoverScroll with jQuery Flipster and expose Flipster display options through the widget configuration.
- Generate OPAC JavaScript from a template and provide a placeholder for missing Amazon covers.

## [1.1] - 2015-10-21

### Fixed

- Correct the configuration page title and breadcrumbs to identify the Cover Flow plugin.

## [1.0] - 2015-08-11

### Added

- First published release: turn saved Koha reports into OPAC coverflow widgets, with YAML report-to-selector mappings, Amazon cover images, and links to catalogue records.

### Changed

- Use large Amazon cover images instead of thumbnails.

## Historical notes

### Tags and package versions

- **`v2.0.0`** is an additional tag for the [same commit][2.0.0-tag] as **2.2.0**;
  it has no separate published GitHub release. It is not the November 2015 release `v2.0`.
- **`v2.2.6`** is the published August 2026 tag between **2.6.5** and **2.6.7**.
  There is no corresponding `v2.6.6` tag or published release. The changelog retains
  the published name instead of assigning a replacement version.
- **`V2.5.6.1`** retains its uppercase prefix in links. Releases **2.5.5 / 2.5.6**,
  **2.5.6.1 / 2.5.7**, and **2.6.1 / 2.6.2** each share a source commit; this does
  not imply identical packaged binaries.
- Source metadata is not a reliable release identifier: `package.json` remains at
  `2.4.47` in later releases, and the Perl module declares `2.6.6` from `v2.2.6`
  through `v2.7.0`. Older builds replace version/date placeholders when packaging.
  The release tag is the identifier used in this file.
- Packaged version mismatches were also verified: the KPZs for `v1.0` and `v1.1`
  identify themselves as `2.00`; those for `v2.2.6`, `v2.6.7`, `v2.6.8`, `v2.6.9`,
  and `v2.7.0` all identify themselves as `2.6.6`.

### Versions recorded only in source history

The following version labels appear in `package.json` history, but have no matching
current tag or published GitHub release. They are listed for completeness without
assigning release dates. Links point to the commits that record each label; their
source changes are covered by the published release history above.

| Version label | Source record |
| --- | --- |
| `2.4.2` | [`3b055bf`](https://github.com/bywatersolutions/koha-plugin-coverflow/commit/3b055bf00b90b61894d1145b991ddd70b531a287) |
| `2.4.9` | [`b15397f`](https://github.com/bywatersolutions/koha-plugin-coverflow/commit/b15397ff93c5881a006459d12d223e0f7da7e131) |
| `2.4.10` | [`c177adf`](https://github.com/bywatersolutions/koha-plugin-coverflow/commit/c177adf8ef68cc8e4904ed0685e2012ca062dd56) |
| `2.4.14` | [`d0ad0c7`](https://github.com/bywatersolutions/koha-plugin-coverflow/commit/d0ad0c7700fe654a945477fec89534085c8b0048) |
| `2.4.15` | [`ccbeb5a`](https://github.com/bywatersolutions/koha-plugin-coverflow/commit/ccbeb5aca3154899b42e4a069cfb518d552deb7d) |
| `2.4.16` | [`29ae74e`](https://github.com/bywatersolutions/koha-plugin-coverflow/commit/29ae74e19e30c30aa2881e63ece1832dd3145918) |
| `2.4.17` | [`06edf8a`](https://github.com/bywatersolutions/koha-plugin-coverflow/commit/06edf8af62b8e9eb1102ede0e70669e2fe8a414f) |
| `2.4.18` | [`e03ba8e`](https://github.com/bywatersolutions/koha-plugin-coverflow/commit/e03ba8e39dbf971e0404f6a43fc5eded122ea6d1) |
| `2.4.20` | [`d2e8e4c`](https://github.com/bywatersolutions/koha-plugin-coverflow/commit/d2e8e4cbcb9f58c975e08ef42a95c507d4504c33) |
| `2.4.30` | [`cef798b`](https://github.com/bywatersolutions/koha-plugin-coverflow/commit/cef798bc938434137b176dc8cd9b06d3e3b0421d) |
| `2.4.31` | [`3a03134`](https://github.com/bywatersolutions/koha-plugin-coverflow/commit/3a0313405c2ffc12e0b662a1bf0f2b1541fd51aa) |
| `2.4.32` | [`c6dfc6d`](https://github.com/bywatersolutions/koha-plugin-coverflow/commit/c6dfc6dde2939e8382947ab70ad629a91ab739e6) |

[keep-a-changelog]: https://keepachangelog.com/en/1.1.0/
[releases]: https://github.com/bywatersolutions/koha-plugin-coverflow/releases
[Unreleased]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.7.0..main
[loader-source]: https://github.com/bywatersolutions/koha-plugin-coverflow/blob/049810dec0c0ea55c75905430aab122b0206ca47/Koha/Plugin/Com/ByWaterSolutions/CoverFlow/opacuserjs.tt#L15-L30
[2.7.0-package]: https://github.com/bywatersolutions/koha-plugin-coverflow/releases/download/v2.7.0/koha-plugin-coverflow-2.7.0.kpz
[2.3.2-package]: https://github.com/bywatersolutions/koha-plugin-coverflow/releases/download/v2.3.2/koha-coverflow-plugin-v2.3.2.kpz
[2.2.1-package]: https://github.com/bywatersolutions/koha-plugin-coverflow/releases/download/v2.2.1/koha-coverflow-plugin-v2.2.1.kpz
[custom-image-followup]: https://github.com/bywatersolutions/koha-plugin-coverflow/commit/d620ce86bc60366a076b599930c6357a9ea39b25
[selector-followup]: https://github.com/bywatersolutions/koha-plugin-coverflow/commit/d8c86a6f257df1e676d1a309800496f292f692e4
[2.0.0-tag]: https://github.com/bywatersolutions/koha-plugin-coverflow/tree/v2.0.0
[2.7.0]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.6.9..v2.7.0
[2.6.9]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.6.8..v2.6.9
[2.6.8]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.6.7..v2.6.8
[2.6.7]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.2.6..v2.6.7
[2.2.6]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.6.5..v2.2.6
[2.6.5]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.6.4..v2.6.5
[2.6.4]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.6.3..v2.6.4
[2.6.3]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.6.2..v2.6.3
[2.6.2]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.6.1..v2.6.2
[2.6.1]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.6.0..v2.6.1
[2.6.0]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.5.9..v2.6.0
[2.5.9]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.5.8..v2.5.9
[2.5.8]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.5.7..v2.5.8
[2.5.7]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/V2.5.6.1..v2.5.7
[2.5.6.1]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.5.6..V2.5.6.1
[2.5.6]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.5.5..v2.5.6
[2.5.5]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.5.4..v2.5.5
[2.5.4]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.5.3..v2.5.4
[2.5.3]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.5.2..v2.5.3
[2.5.2]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.5.1..v2.5.2
[2.5.1]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.5.0..v2.5.1
[2.5.0]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.47..v2.5.0
[2.4.47]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.46..v2.4.47
[2.4.46]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.45..v2.4.46
[2.4.45]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.44..v2.4.45
[2.4.44]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.43..v2.4.44
[2.4.43]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.42..v2.4.43
[2.4.42]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.41..v2.4.42
[2.4.41]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.40..v2.4.41
[2.4.40]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.39..v2.4.40
[2.4.39]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.38..v2.4.39
[2.4.38]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.37..v2.4.38
[2.4.37]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.36..v2.4.37
[2.4.36]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.35..v2.4.36
[2.4.35]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.34..v2.4.35
[2.4.34]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.33..v2.4.34
[2.4.33]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.29..v2.4.33
[2.4.29]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.28..v2.4.29
[2.4.28]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.27..v2.4.28
[2.4.27]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.26..v2.4.27
[2.4.26]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.25..v2.4.26
[2.4.25]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.24..v2.4.25
[2.4.24]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.23..v2.4.24
[2.4.23]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.22..v2.4.23
[2.4.22]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.21..v2.4.22
[2.4.21]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.19..v2.4.21
[2.4.19]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.13..v2.4.19
[2.4.13]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.12..v2.4.13
[2.4.12]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.11..v2.4.12
[2.4.11]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.8..v2.4.11
[2.4.8]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.7..v2.4.8
[2.4.7]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.6..v2.4.7
[2.4.6]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.5..v2.4.6
[2.4.5]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.4..v2.4.5
[2.4.4]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.3..v2.4.4
[2.4.3]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.1..v2.4.3
[2.4.1]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.4.0..v2.4.1
[2.4.0]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.3.2..v2.4.0
[2.3.2]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.3.1..v2.3.2
[2.3.1]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.3..v2.3.1
[2.3]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.2.1..v2.3
[2.2.1]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.2.0..v2.2.1
[2.2.0]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.1..v2.2.0
[2.1]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v2.0..v2.1
[2.0]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v1.1..v2.0
[1.1]: https://github.com/bywatersolutions/koha-plugin-coverflow/compare/v1.0..v1.1
[1.0]: https://github.com/bywatersolutions/koha-plugin-coverflow/releases/tag/v1.0
