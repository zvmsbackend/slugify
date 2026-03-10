///|
test "slugify default behavior" {
  assert_eq(slugify("Hello, World!"), "hello-world")
  assert_eq(slugify("  multiple   spaces "), "multiple-spaces")
  assert_eq(slugify("Cr\u{00E8}me br\u{00FB}l\u{00E9}e"), "creme-brulee")
}

///|
test "slugify normalizes decomposed accents" {
  assert_eq(slugify("Cafe\u{0301}"), "cafe")
}

///|
test "slugify normalizes fullwidth forms" {
  assert_eq(slugify("ＡＢＣ １２３"), "abc-123")
}

///|
test "slugify removes non latin by default" {
  assert_eq(slugify("中文标题"), "")
}

///|
test "slugify supports custom options" {
  let options : SlugOptions = {
    separator: '_',
    lowercase: false,
    trim_separator: true,
    max_length: Some(7),
    ascii_only: true,
    fallback: None,
  }
  assert_eq(slugify("Hello MoonBit", options~), "Hello_M")
}

///|
test "slugify supports fallback when output is empty" {
  let options : SlugOptions = {
    ..SlugOptions::default(),
    fallback: Some("n-a"),
  }
  assert_eq(slugify("中文标题", options~), "n-a")
}

///|
test "slugify supports custom rules" {
  let rules = RuleSet::default().extend(char_map=[('\u{2764}', "love")], separator_chars=[
    ' ',
  ])
  assert_eq(slugify("I \u{2764} MoonBit", rules~), "i-love-moonbit")
}

///|
test "slugify handles supplementary chars with ascii-only default" {
  assert_eq(slugify("A\u{1F600}B"), "ab")
}

///|
test "slugify can keep supplementary chars when configured" {
  let options : SlugOptions = { ..SlugOptions::default(), ascii_only: false }
  assert_eq(slugify("Hi \u{1F600} Moon", options~), "hi-\u{1F600}-moon")
}

///|
test "slugify can map supplementary chars via rules" {
  let rules = RuleSet::new(char_map=[('\u{1F600}', "smile")])
  assert_eq(slugify("A \u{1F600} B", rules~), "a-smile-b")
}

///|
test "ruleset merge uses right precedence for char map" {
  let base = RuleSet::new(char_map=[('\u{2764}', "love")])
  let overlay = RuleSet::new(char_map=[('\u{2764}', "heart")])
  let merged = base.merge(overlay)
  assert_eq(slugify("I \u{2764}", rules=merged), "i-heart")
}

///|
test "ruleset extend unions separator chars" {
  let rules = RuleSet::default().extend(separator_chars=['|'])
  assert_eq(slugify("A|B", rules~), "a-b")
}

///|
test "ruleset word map applies longest match at boundaries" {
  let rules = RuleSet::new(word_map=[("new", "n"), ("new york", "ny")])
  assert_eq(slugify("new york city", rules~), "ny-city")
}

///|
test "ruleset word map does not match inside words" {
  let rules = RuleSet::new(word_map=[("cat", "feline")])
  assert_eq(slugify("concatenate cat", rules~), "concatenate-feline")
}
