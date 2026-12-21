# Solution: Google carousel extractor

This solution was written with Claude Code (an AI coding assistant) and
reviewed and tested by me, Kyrylo Buchynskyi. It is my first Ruby project.

It reads a saved Google results page and returns the items of its carousel
(paintings, albums, movies...) as an array of hashes. It makes no HTTP
requests.

## How to run

```sh
bundle install
bundle exec rspec          # tests
bundle exec rubocop        # style check
bundle exec rake           # both

bin/extract files/van-gogh-paintings.html                  # JSON array
bin/extract --key artworks files/van-gogh-paintings.html   # same shape as files/expected-array.json
bundle exec rake fixtures                                  # write the two test variants to tmp/fixtures/
```

Without Ruby on the machine (the full `ruby` image, because one of
RuboCop's gems is compiled during install):

```sh
docker run --rm -v "$PWD":/app -w /app ruby:3.4 sh -c "bundle install --quiet && bundle exec rspec"
```

From Ruby:

```ruby
require_relative 'lib/google_carousel'
GoogleCarousel.extract(File.read('files/van-gogh-paintings.html'))
# => [{ name: "The Starry Night", extensions: ["1889"],
#       link: "https://www.google.com/search?...", image: "data:image/jpeg;base64,..." }, ...]
```

`extensions` is left out when the page shows nothing under the name, as in
`expected-array.json`. `image` is `nil` when the page holds no thumbnail
for the item.

## Code

- `lib/google_carousel/extractor.rb` finds the carousel and builds the items.
- `lib/google_carousel/caption.rb` reads the name and the lines under it.
- `lib/google_carousel/inline_images.rb` reads the base64 thumbnails from the
  inline scripts.
- `lib/google_carousel/thumbnail.rb` picks the thumbnail for one `<img>`.
- `bin/extract` is the command line tool.
- `spec/support/fixture_builder*` builds the two extra test pages.

## Approach

Google renames its CSS classes often, so the code uses page structure, not
class names:

1. Every carousel entry has a link that starts a new search for the entity.
   Google marks those links with the `stick=` parameter.
2. The entry is the largest element around such a link that holds no other
   entity link. It also holds the thumbnail and the caption.
3. Entries with an `<img>` that share a parent form a list. The carousel is
   the list with the most thumbnails; ties go to the longer list.
4. The caption is the smallest element that holds all text of the entry.
   Its first child is the name and the other children are the extensions.
   When the link has an `aria-label` (some layouts wrap long names over
   several lines), the label is the name.
5. The link is made absolute with `https://www.google.com`.

Thumbnails are found in this order:

1. Google puts the first thumbnails in inline scripts:
   `var s='data:image/jpeg;base64,...';var ii=['dimg_..._1'];_setImagesSrc(ii,s,r);`.
   The code reads every such script into a map from `<img>` id to data URI.
   So each image is matched by the id of its `<img>`, not by order. The
   strings are JavaScript literals, so escapes like `\x3d` are decoded.
2. Otherwise the lazy-load URL in `data-src`.
3. Otherwise `src`, if it is a real data URI or `http(s)` URL (not the 1x1
   GIF placeholder).
4. Otherwise `nil`.

## The two extra test pages

Google no longer shows this carousel (I checked in December 2026), so I
could not save new result pages. Instead, `spec/support/fixture_builder.rb`
builds two variants of the challenge page with Nokogiri. The build is
deterministic and runs in the spec setup in about a second. I chose this
over committing the generated HTML: the builder is the only source, and the
pages cannot drift from it. `bundle exec rake fixtures` writes them out to
look at.

- **Renamed classes** (`renamed_classes.rb`). Every class and id gets a new
  random-looking name, used consistently (also in `<style>` rules, aria
  references and the ids in the image scripts). Attributes are shuffled,
  each entry gets one or two extra wrapper `<div>`s, and the image scripts
  swap places. This tests that nothing depends on class names or on the
  order of the scripts. Expected output: `expected-array.json`, unchanged.
- **Panel layout** (`panel_layout.rb`). Each entry is rebuilt like a
  knowledge panel row: the link is an empty overlay that points to the
  title with `aria-labelledby`. The title, the image and the year are its
  siblings, at other depths, and the year is in its own block. 4 of the 8
  inline image scripts are removed and those images get a `data-src` URL
  instead (made-up URLs). 2 entries lose their `data-src`, so they have no
  image. A "People also search for" list of entity links without images
  is added. Expected output: `expected-array.json` with those image
  changes. The spec derives it from the JSON file.

These variants are my guesses at how Google's markup changes. They are not
real Google pages.

## Results

| Page | Items | Inline base64 | `data-src` URL | No image | No extensions |
| --- | --- | --- | --- | --- | --- |
| `files/van-gogh-paintings.html` | 47 | 8 | 39 | 0 | 4 |
| Renamed classes variant | 47 | 8 | 39 | 0 | 4 |
| Panel layout variant | 47 | 4 | 41 | 2 | 4 |

The van Gogh output equals `files/expected-array.json`, key order included.
So does the renamed variant. The panel variant equals the derived array.
The extractor needed no change for either variant.

Which items have no inline image, and why: on the van Gogh page only the 8
paintings shown at first get a base64 image in the scripts. The other 39
are hidden (`display:none`) until the carousel is expanded. Their `<img>`
has a 1x1 placeholder in `src` and the real URL in `data-src`, which the
browser loads later. `expected-array.json` uses these `data-src` URLs, so
the code returns them too. It only copies the URL from the HTML; nothing is
downloaded. If only inline images are wanted, removing the `data-src` step
in `thumbnail.rb` is enough.

## What was hard

- Choosing what to rely on. Class names change, so the code relies on the
  `stick=` links and on the shape of the tree around them.
- Finding the entry when the link does not wrap the image and the caption
  (the panel layout). This is why the code works with "the element around
  the link" and not with the link itself.
- Telling the carousel apart from other lists of entity links on the page.
- The base64 strings in the scripts are escaped JavaScript.
- Getting test pages: the carousel is gone from Google, so the extra pages
  had to be built from the challenge page.

## Known limits

- It depends on the `stick=` parameter in entity links. If Google drops it,
  nothing is found.
- It returns one carousel per page. A carousel with only one entry is
  ignored, so that a single stray link is not taken for a carousel.
- Extensions are plain strings. The code does not know if a line is a year
  or something else.
- Pages saved with "Save page as... complete" have local file paths in
  `src`; those images come back as `nil`.
- The page is read as UTF-8.
- Inline images are read with regular expressions. If Google changes that
  script a lot, the code falls back to `data-src` or `nil`.
- Only one real page was tested; the two others are generated variants.
- Tested on Ruby 3.4 only (the Gemfile allows 3.2 and newer, as Nokogiri
  1.19 needs).
