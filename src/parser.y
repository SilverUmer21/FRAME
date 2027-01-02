%require "3.8"
%language "c++"
%define api.namespace {frame}
%define api.parser.class {Parser}
%define api.value.type variant
%define api.token.constructor
%define parse.error detailed
%define parse.lac full
%locations
%parse-param {frame::Program& program}

%code requires {
    #include "ast.hpp"
}

%code provides {
    frame::Parser::symbol_type yylex();
}

%code {
    #include <stdexcept>
    #include <string>
    #include <utility>
}

%token END 0 "end of file"
%token PRINT "print"
%token SLOT "slot"
%token CHANGE "change"
%token AT "at"
%token SIZE "size"
%token COMMA ","
%token SEPARATOR "::"
%token <std::string> NAME "name"
%token LBRACKET "["
%token RBRACKET "]"
%token PLUS "+"
%token <std::int64_t> INTEGER "integer"
%token CHOOSE "choose"
%token CYCLE "cycle"
%token OTHERWISE "otherwise"
%token LBRACE "{"
%token RBRACE "}"
%token LT "<"
%token LE "<="
%token GT ">"
%token GE ">="
%token EQ "=="
%token NE "!="
%token AND "&&"
%type <std::vector<frame::Comparison>> condition
%type <frame::Statement> statement
%type <frame::Block> block statements optional_else
%type <frame::Comparison> comparison
%type <frame::Relation> relation
%type <frame::Operand> operand
%type <frame::Sum> expression
%type <frame::Index> indexed
%type <std::vector<frame::Sum>> array_values array_elements
%start input

%%

input:
    statement       { program.statements.push_back(std::move($1)); }
  | input statement { program.statements.push_back(std::move($2)); }
;

statement:
    PRINT LBRACKET expression RBRACKET { $$ = frame::Print{std::move($3), @1.begin.line}; }
  | SLOT LBRACKET NAME SEPARATOR expression RBRACKET
      { $$ = frame::Store{std::move($3), std::move($5), @3.begin.line, true}; }
  | SLOT LBRACKET NAME SEPARATOR LBRACKET array_values RBRACKET RBRACKET
      { $$ = frame::Array{std::move($3), std::move($6), @3.begin.line}; }
  | CHANGE LBRACKET indexed SEPARATOR expression RBRACKET
      { $$ = frame::ElementStore{std::move($3), std::move($5)}; }
  | CHANGE LBRACKET NAME SEPARATOR expression RBRACKET
      { $$ = frame::Store{std::move($3), std::move($5), @3.begin.line, false}; }
  | CHOOSE LBRACKET condition RBRACKET block optional_else
      { $$ = std::make_unique<frame::Branch>(
          frame::Branch{std::move($3), std::move($5), std::move($6)}); }
  | CYCLE LBRACKET condition RBRACKET block
      { $$ = std::make_unique<frame::Cycle>(
          frame::Cycle{std::move($3), std::move($5)}); }
;

block:
    LBRACE statements RBRACE { $$ = std::move($2); }
;

statements:
    %empty { $$ = frame::Block{}; }
  | statements statement { $$ = std::move($1); $$.push_back(std::move($2)); }
;

optional_else:
    %empty { $$ = frame::Block{}; }
  | OTHERWISE block { $$ = std::move($2); }
;

condition:
    comparison { $$.push_back(std::move($1)); }
  | condition AND comparison { $$ = std::move($1); $$.push_back(std::move($3)); }
;

comparison:
    expression relation expression
      { $$ = frame::Comparison{std::move($1), $2, std::move($3), @2.begin.line}; }
;

relation:
    LT { $$ = frame::Relation::less; }
  | LE { $$ = frame::Relation::less_equal; }
  | GT { $$ = frame::Relation::greater; }
  | GE { $$ = frame::Relation::greater_equal; }
  | EQ { $$ = frame::Relation::equal; }
  | NE { $$ = frame::Relation::not_equal; }
;

expression:
    operand                 { $$.terms.push_back(std::move($1)); }
  | expression PLUS operand { $$ = std::move($1); $$.terms.push_back(std::move($3)); }
;

operand:
    INTEGER { $$ = $1; }
  | NAME { $$ = std::move($1); }
  | indexed { $$ = std::move($1); }
  | SIZE LBRACKET NAME RBRACKET { $$ = frame::Size{std::move($3), @1.begin.line}; }
;

indexed:
    AT LBRACKET NAME SEPARATOR expression RBRACKET
      { $$ = frame::Index{std::move($3), std::make_unique<frame::Sum>(std::move($5)), @1.begin.line}; }
;

array_values:
    %empty { $$ = std::vector<frame::Sum>{}; }
  | array_elements { $$ = std::move($1); }
;

array_elements:
    expression { $$.push_back(std::move($1)); }
  | array_elements COMMA expression { $$ = std::move($1); $$.push_back(std::move($3)); }
;

%%

void frame::Parser::error(const location_type& loc, const std::string& message) {
    throw std::runtime_error(std::to_string(loc.begin.line) + ": " + message);
}
