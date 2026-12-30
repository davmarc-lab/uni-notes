local ls = require("luasnip")

-- for this project remove code snippets
local vscode = require("luasnip.loaders.from_vscode")
vscode.clean()

local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node
local f = ls.function_node

local fake_indent = "    "

local function make_group(trig, cmd, pre_label, desc)
    return s({ trig = trig, dscr = desc }, {
        t("\\" .. cmd .. "{"),
        i(1, ""),
        t("}"),
        t("\\label{" .. pre_label .. ":"),
        i(2, ""),
        f(function(args)
            local title = args[1][1] or ""
            -- lowercase
            local label = title:lower()
            -- replace non-alphanumeric characters with underscores
            label = label:gsub("[^a-zA-Z0-9]+", "_")
            -- trim potential leading/trailing underscores
            label = label:gsub("^_+", ""):gsub("_+$", "")
            return "_" .. label
        end, { 1 }),
        t({ "} % (fold)", "" }),
        i(0),
        t({ "", "% " .. cmd .. " " }),
        f(function(args)
            return args[1][1]
        end, { 1 }),
        t(" (end)"),
    })
end

local function make_quote(trig, env, desc)
    return s({ trig = trig, dscr = desc, indet = true }, {
        t("\\begin{" .. env .. "}"),
        i(1),
        t({ "", fake_indent }),
        f(function(_, snip)
            return snip.env.TM_SELECTED_TEXT
        end),
        i(0),
        t({ "", "\\end{" .. env .. "}" }),
    })
end

local function make_math_block(trig, env, desc)
    return s({ trig = trig, dscr = desc, indet = true }, {
        t("\\begin{" .. env .. "}{"),
        i(1),
        t("}{"),
        i(2),
        t("}"),
        t({ "", fake_indent }),
        i(0),
        t({ "", "\\end{" .. env .. "}" }),
    })
end

local function make_wrappable(trig, cmd, desc)
    return s({ trig = trig, dscr = desc .. " (opt wrap)", indet = true }, {
        t("\\" .. cmd .. "{"),
        f(function(_, snip)
            return snip.env.TM_SELECTED_TEXT
        end),
        i(1, ""),
        t("}"),
    })
end

local function make_math_double_operators(trig, cmd, desc)
    return s({ trig = trig, dscr = desc, indet = false }, {
        t("\\" .. cmd .. "_{"),
        i(1),
        t("}{"),
        i(2),
        t("}"),
        i(0),
    })
end

local function make_math_triple_operators(trig, cmd, desc)
    return s({ trig = trig, dscr = desc, indet = false }, {
        t("\\" .. cmd .. "_{"),
        i(1),
        t("}^{"),
        i(2),
        t("}{"),
        i(3),
        t("}"),
        i(0),
    })
end

local function make_shortcut(trig, cmd, desc)
    return s({ trig = trig, dscr = desc, indet = false }, {
        t("\\" .. cmd .. " "),
    })
end

return {
    -- ==== WRAPPERS ====
    make_wrappable("red", "red", "Red text \\red{}"),
    make_wrappable("blue", "blue", "Blue text \\blue{}"),
    make_wrappable("bold", "textbf", "Bold text \\textbf{}"),
    make_wrappable("italic", "textit", "Italic text \\textit{}"),
    make_wrappable("tt", "texttt", "Code text \\texttt{}"),
    make_wrappable("ac", "ac", "Acronym \\ac{}"),
    make_wrappable("text", "text", "Normal text \\text{}"),

    s({ trig = "el", dscr = "Empty Line \\emptyln", indent = true }, {
        t({ "\\emptyln{}", "" }),
    }),
    s({ trig = "link", desc = "Link (\\hyperref[]{})" }, {
        t("\\hyperref["),
        i(2),
        t("]{"),
        i(1),
        t("}"),
        i(0),
    }),
    s({ trig = "item", dscr = "Item new line", indent = true }, {
        t({ "", "\\item " }),
        i(0),
    }),
    s({ trig = "task", dscr = "Task new line", indent = true }, {
        t({ "", "\\task " }),
        i(0),
    }),
    s({ trig = "bitem", dscr = "Bold Item new line", indent = true }, {
        t({ "", "\\item \\textbf{" }),
        i(1),
        t("}"),
        i(0),
    }),
    s({ trig = "ditem", dscr = "Description Item new line", indent = true }, {
        t({ "", "\\item[" }),
        i(1),
        t("] "),
        i(0),
    }),
    s({ trig = "mize", dscr = "Itemize environment (opt wrap)", indet = true }, {
        t({ "\\begin{itemize}", "\t\\item " }),
        f(function(_, snip)
            return snip.env.TM_SELECTED_TEXT
        end),
        i(0, ""),
        t({ "", "\\end{itemize}" }),
    }),
    s({ trig = "multimize", dscr = "Itemize environment multiple columns (opt wrap)", indet = true }, {
        t("\\begin{multicols}{"),
        i(1, "2"),
        t({ "}", "" }),
        t({ fake_indent .. "\\begin{itemize}", "\t\\item " }),
        f(function(_, snip)
            return snip.env.TM_SELECTED_TEXT
        end),
        i(0, ""),
        t({ "", fake_indent .. "\\end{itemize}", "\\end{multicols}" }),
    }),
    s({ trig = "bullets", dscr = "Bullet list using tasks env (opt wrap)", indet = true }, {
        t("\\begin{tasks}("),
        i(1, "2"),
        t({ ")" }),
        t({ fake_indent, "\t\\task " }),
        f(function(_, snip)
            return snip.env.TM_SELECTED_TEXT
        end),
        i(0, ""),
        t({ "", "\\end{tasks}" }),
    }),
    s({ trig = "enumerate", dscr = "Enumerate environment (opt wrap)", indet = true }, {
        t({ "\\begin{enumerate}", "\t\\item " }),
        f(function(_, snip)
            return snip.env.TM_SELECTED_TEXT
        end),
        i(0, ""),
        t({ "", "\\end{enumerate}" }),
    }),
    s({ trig = "description", dscr = "Description environment", indet = true }, {
        t({ "\\begin{description}", "\t\\item[" }),
        i(1, ""),
        t("] "),
        i(0, ""),
        t({ "", "\\end{description}" }),
    }),
    s({ trig = "cimage", dscr = "Center Image", indet = true }, {
        t({ "\\begin{cimage}", fake_indent }),
        i(0),
        t({ "", "\\end{cimage}", "" }),
    }),

    s({ trig = "ieq", dscr = "Inline equation" }, {
        t("$"),
        f(function(_, snip)
            return snip.env.TM_SELECTED_TEXT
        end),
        i(1),
        t("$"),
    }),
    s({ trig = "eq", dscr = "Equation block", indet = true }, {
        t({ "\\[", fake_indent }),
        i(1),
        t({ "", "\\]" }),
        i(0),
    }),
    s({ trig = "neq", dscr = "Notion Equation block", indet = true }, {
        t({ "\\[", fake_indent .. "\\begin{aligned}", fake_indent .. fake_indent }),
        i(0),
        t({ "", fake_indent .. "\\end{aligned}", "\\]" }),
    }),
    s({ trig = "beq", dscr = "Numbered equation block", indet = true }, {
        t("\\begin{equation}\\label{"),
        i(2),
        t({ "}", fake_indent }),
        i(1),
        t({ "", "\\end{equation}", "" }),
        i(0),
    }),
    s({ trig = "begin", dscr = "Begin environment block", indet = true }, {
        t("\\begin{"),
        i(1, ""),
        t({ "}" }),
        i(2),
        t({ "", fake_indent }),
        f(function(_, snip)
            return snip.env.TM_SELECTED_TEXT
        end),
        i(0),
        t({ "", "\\end{" }),
        f(function(args)
            return args[1][1]
        end, { 1 }),
        t("}"),
    }),
    s({ trig = "table", dscr = "Begin table environment", indet = true }, {
        t("\\begin{ctable}{"),
        i(1, ""),
        t({ "}", fake_indent }),
        f(function(_, snip)
            return snip.env.TM_SELECTED_TEXT
        end),
        i(0),
        t({ "", "\\end{ctable}" }),
    }),
    -- quotes
    make_quote("quote", "quote", "Quote environment"),
    make_quote("note", "note", "Note environment"),
    make_quote("tip", "tip", "Tip environment"),
    make_quote("warning", "warning", "Warning environment"),
    make_quote("critical", "critical", "Critical environment"),
    -- page sections
    make_group("chap", "chapter", "chap", "Labeled chapter"),
    make_group("sec", "section", "sec", "Labeled section"),
    make_group("sub", "subsection", "sub", "Labeled subsection"),
    make_group("subs", "subsubsection", "sub", "Labeled subsubsection"),
    make_group("par", "paragraph", "par", "Labeled paragraph"),
    -- math
    make_math_block("definition", "definition", "Definition tcolorbox"),
    make_math_block("theorem", "theorem", "Theorem tcolorbox"),
    make_math_block("proof", "outerproof", "Outer proof tcolorbox"),
    make_math_block("proposition", "proposition", "Proposition tcolorbox"),
    make_math_block("lemma", "lemma", "Lemma tcolorbox"),
    make_math_block("corollary", "corollary", "Corollary tcolorbox"),
    make_math_block("example", "example", "Example tcolorbox"),
    make_math_block("remark", "remark", "Remark tcolorbox"),
    make_math_block("axiom", "axiom", "Axiom tcolorbox"),
    -- codeblock
    s({ trig = "codeblock", dscr = "Code Block", indet = true }, {
        t("\\begin{codeblock}["),
        i(1, "bash"),
        t("]{"),
        i(2),
        t({ "}", "" }),
        f(function(_, snip)
            return snip.env.TM_SELECTED_TEXT
        end),
        i(0),
        t({ "", "\\end{codeblock}" }),
    }),

    -- LaTeX symbols
    make_shortcut("infinity", "infty", "Infinity Symbol \\infty"),
    make_shortcut("cdot", "cdot", "Cdot Symbol \\cdot"),
    make_shortcut("dots", "dots", "Dots Symbol \\dots"),
    make_shortcut("times", "times", "Times Symbol \\times"),
    make_shortcut("ts", "to^*", "To Star"),
    make_shortcut("space", ",", "Small Space Symbol \\,"),
    make_shortcut("tms", "times", "Times Symbol \\times"),
    make_shortcut("sset", "subset", "Subset Symbol \\subset"),
    make_shortcut("sseteq", "subseteq", "Subseteq Symbol \\subseteq"),
    make_shortcut("models", "models", "Models Symbol \\models"),
    make_shortcut("true", "top", "Top Symbol \\top"),
    make_shortcut("false", "bot", "Bot Symbol \\bot"),
    make_shortcut("in", "in", "In Symbol \\in"),
    make_shortcut("neg", "neg\\,", "Neg Symbol \\neg"),
    make_shortcut("and", "land", "And Symbol \\and"),
    make_shortcut("or", "lor", "Or Symbol \\or"),
    make_shortcut("to", "to", "To Symbol \\to"),
    make_shortcut("mapsto", "mapsto", "Mapsto Symbol \\mapsto"),
    make_shortcut("iff", "iff", "Iff Symbol \\iff"),
    make_shortcut("equiv", "equiv", "Equiv Symbol \\equiv"),
    make_shortcut("deduction", "vdash", "Vdash Symbol \\vdash"),
    make_shortcut("quad", "quad", "Quad Symbol \\quad"),
    make_shortcut("forall", "forall\\,", "For all Symbol \\forall"),
    make_shortcut("exists", "exists\\,", "Exists Symbol \\exists"),
    make_shortcut("circ", "bigcirc\\,", "Big Circ Symbol \\bigcirc"),
    make_shortcut("box", "Box\\,", "Box Symbol \\Box"),
    make_shortcut("diamond", "Diamond\\,", "Diamond Symbol \\Diamond"),
    make_shortcut("until", "until", "Custom Until Symbol u"),
    make_shortcut("then", "Rightarrow", "Rightarrow Symbol \\Rightarrow"),
    s({ trig = "pair", dscr = "Pair (1, 2)", indet = false }, {
        t("\\pair{"),
        i(1),
        t("}{"),
        i(2),
        t("}"),
        i(0),
    }),
    s({ trig = "lower", dscr = "Lower", indet = false }, {
        t("_{"),
        i(1),
        t("}"),
        i(0)
    }),
    s({ trig = "higher", dscr = "Higher", indet = false }, {
        t("^{"),
        i(1),
        t("}"),
        i(0)
    }),
    make_wrappable("cal", "mathcal", "Mathcal \\mathcal"),
    make_wrappable("pt", "pt", "Left Right Round Brackets"),
    make_wrappable("ps", "ps", "Left Right Square Brackets"),
    make_wrappable("pg", "pg", "Left Right Curly Brackets"),
    make_wrappable("angle", "ag", "Left Right Angles"),
    s({ trig = "dfrac", dscr = "Display Fraction \\displaystyle\\frac", indet = false }, {
        t("\\dfrac{"),
        i(1, "1"),
        t("}{"),
        i(2, "2"),
        t("}"),
        i(0),
    }),
    s({ trig = "frac", dscr = "Fraction \\frac", indet = false }, {
        t("\\frac{"),
        i(1, "1"),
        t("}{"),
        i(2, "2"),
        t("}"),
        i(0),
    }),
    s({ trig = "drt", dscr = "Derivative Grammar", indet = false }, {
        t("\\overset{*}{\\implies}"),
    }),
    s({ trig = "ldrt", dscr = "Left Derivative Grammar", indet = false }, {
        t("\\underset{lm}{\\implies}"),
    }),
    s({ trig = "rdrt", dscr = "Right Derivative Grammar", indet = false }, {
        t("\\underset{rm}{\\implies}"),
    }),
    s({ trig = "aligned", dscr = "Aligned Block in Equations", indet = true }, {
        t({ "\\begin{aligned}", fake_indent .. "&" }),
        i(0),
        t({ "", "\\end{aligned}" }),
    }),
    s({ trig = "vc", dscr = "From a1, ..., an", indet = false }, {
        t("\\vc{"),
        i(1),
        t("}{"),
        i(2),
        t("}"),
        i(0),
    }),
    s({ trig = "for", dscr = "For i from 0 to n", indet = false }, {
        t("\\for["),
        i(1),
        t("]["),
        i(2),
        t("]["),
        i(3),
        t("]"),
        i(0),
    }),
    s({ trig = "bayes", dscr = "Bayes", indet = false }, {
        t("\\ba["),
        i(1),
        t("]{"),
        i(2),
        t("}{"),
        i(3),
        t("}"),
        i(0),
    }),
    s({ trig = "overset", dscr = "Overset", indet = false }, {
        t("\\overset{"),
        i(1),
        t("}{"),
        i(2),
        t("}"),
        i(0),
    }),
    s({ trig = "modus", dscr = "Modus Ponens", indet = false }, {
        t("\\dfrac{\\vdash "),
        i(1),
        t("}{\\vdash "),
        i(2),
        t("}"),
        i(0),
    }),
    make_math_triple_operators("sum", "sum", "Sum \\sum"),
    make_math_triple_operators("prod", "prod", "Prod \\prod"),
    make_math_double_operators("max", "max", "Max \\max"),
    make_math_double_operators("min", "min", "Min \\min"),
    make_math_double_operators("argmax", "argmax", "Argmax \\argmax"),
    make_math_double_operators("argmin", "argmin", "Argmin \\argmin"),
}
