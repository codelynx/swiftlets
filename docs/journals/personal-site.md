# Building a personal journal with the installed CLI

## Setup

- Started with the CLI installer and a separate local Git repository. No framework edits.
- Ran `./install-cli.sh ../Swiftlets-Journal-Tools` from Swiftlets, then used the sibling installation for `swiftlets new kaz-journal`. The installer builds the release tools before creating its destination.
- The review raised four things to try in the site. Check active navigation, form field values, validation status with the normal layout and shared component names. Distinguish observed issues from predictions.

## Five-page preview

- The installer took about 24 seconds. The first site build compiled all five pages. The article and listing read the same title from one Swift entry. A shared layout plus an article-scoped component worked without framework edits.
- Active navigation needed a String cast from the route environment and a separate check for the article detail page. The menu uses aria-current for the page or section.
- Preserving submitted values required value for Input and content for TextArea. The label uses a separate id on each field. I used a hidden field to distinguish first load from a blank submission.
- Invalid submissions keep the normal page head and HTTP 200. I did not attempt a custom 422 document. There is no delivery or storage. On macOS the checks covered blank fields, whitespace and HTML-like text.
- I used ArticleCard for the listing. The reviewer reported a collision with Card. I did not independently reproduce that collision.
- The desktop light and mobile dark previews used 1100 and 390 CSS pixels respectively. The second article and a menu change remain for the owner to try from the documentation.
- An Ubuntu ARM64 container with two CPUs and 2 GiB using Swift 6.0.3 built the site in 6.69 seconds. The container peak through build completion was 353.4 MiB, including caches and startup. The first socket check waited for EOF, so I read the HTTP status line directly instead. All five routes returned 200 on Linux and macOS.

## Waiting for the owner’s experience

Record what was hard to discover when adding an article and changing navigation. Rank the top three problems after that exercise.
