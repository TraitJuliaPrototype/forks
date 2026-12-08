# CellTypes: the trait of the cell types the reader parses or converts into, as values (forks/, W-191).
#
# A column's cell type is chosen by the data: the reader detects it, promotes it, and parses into it. It holds the
# type as a value (`Int64`, `Date`, `String`) and runs code chosen by that value. A value of `CellType` is such a
# type, so a closed build splits the code a type value chooses over the members, as a Rust `match` over an
# enum's variants (Arrow's and Polars' `DataType`); a session dispatches once per column as before. CSV declares
# its own cell types a member (`ColumnParsers`, `CSVInlineStringsExt`); a cell type of the user's joins with
# `@implement CSV.CellTypes.CellType Type{T} begin cellname(T) = :T end`, beside its `tryparse` method, and states
# which parser the reader calls (`cellparser`): the declaration replaces finding a parser by reflection, which a
# closed build cannot answer.
module CellTypes
using TraitWorld
@trait_module
export CellType, cellname, cellparser, TextType, textname
"""
A cell type the reader parses or converts into, as a value; `cellname(T)` is its name. `cellparser(T)` says how a
field's bytes parse into it: `:parsers`, by `Parsers.tryparse(T, buf, i, j)` on the bytes, or `:base` (the default),
by `Base.tryparse(T, s)` on the field as a `String`.
"""
@trait CellType begin
    cellname(T::CellType)::Symbol
    cellparser(T::CellType)::Symbol = :base
end
"""
A string type the reader converts text cells into, as a value: `String`, `Symbol`, CSV's own `DataString`, and
the types an extension declares (InlineStrings' widths, in `CSVInlineStringsExt`). A requested string type
(`stringtype=`, `types=`) is such a value: the reader converts to it through code chosen by its type, which a
closed build splits over the string types the program has. A string type of a package of its own joins with
`@implement CSV.CellTypes.TextType Type{S} begin textname(S) = :S end`.
"""
@trait TextType begin
    textname(S::TextType)::Symbol
end
end
