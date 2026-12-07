package policy

import "github.com/microcosm-cc/bluemonday"

var BodyPolicy *bluemonday.Policy
var TitlePolicy *bluemonday.Policy

func goelandPolicy() *bluemonday.Policy {

	p := bluemonday.NewPolicy()

	p.AllowStandardAttributes()
	p.AllowStandardURLs()

	// "article" and "aside" are permitted and takes no attributes
	p.AllowElements("article", "aside")
	// "figure" is permitted and takes no attributes
	p.AllowElements("figure")
	// "section" is permitted and takes no attributes
	p.AllowElements("section")
	// "summary" is permitted and takes no attributes
	p.AllowElements("summary")

	// "h1" through "h6" are permitted and take no attributes
	p.AllowElements("h1", "h2", "h3", "h4", "h5", "h6")
	// "hgroup" is permitted and takes no attributes
	p.AllowElements("hgroup")

	// "blockquote" is permitted, including the "cite" attribute which must be
	// a standard URL.
	p.AllowAttrs("cite").OnElements("blockquote")

	// "br" "div" "hr" "p" "span" "wbr" are permitted and take no attributes
	p.AllowElements("br", "hr", "p", "span", "wbr")

	// "a" is permitted
	p.AllowAttrs("href").OnElements("a")

	// The following are all inline phrasing elements
	p.AllowElements("abbr", "acronym", "cite", "code", "dfn", "em",
		"figcaption", "mark", "s", "samp", "strong", "sub", "sup", "var")

	// "q" is permitted and "cite" is a URL and handled by URL policies
	p.AllowAttrs("cite").OnElements("q")

	// "time" is permitted
	p.AllowAttrs("datetime").Matching(bluemonday.ISO8601).OnElements("time")

	// block and inline elements that impart no semantic meaning but style the
	// document
	p.AllowElements("b", "i", "pre", "small", "strike", "tt", "u")

	// "bdi" "bdo" are permitted
	p.AllowAttrs("dir").Matching(bluemonday.Direction).OnElements("bdi", "bdo")

	// "rp" "rt" "ruby" are permitted
	p.AllowElements("rp", "rt", "ruby")

	p.AllowLists()
	p.AllowTables()

	p.AllowAttrs("alt").Matching(bluemonday.Paragraph).OnElements("img")
	p.AllowAttrs("src").OnElements("img")

	return p
}

func init() {
	BodyPolicy = goelandPolicy()
	TitlePolicy = bluemonday.StrictPolicy()
}
