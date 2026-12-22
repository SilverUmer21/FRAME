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
%token SEPARATOR "::"
%token <std::string> NAME "name"
%token LBRACKET "["
%token RBRACKET "]"
%token PLUS "+"
%token <std::int64_t> INTEGER "integer"
%type <std::variant<frame::Print, frame::Store>> statement
%type <frame::Operand> operand
%type <frame::Sum> expression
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
  | CHANGE LBRACKET NAME SEPARATOR expression RBRACKET
      { $$ = frame::Store{std::move($3), std::move($5), @3.begin.line, false}; }
;

expression:
    operand                 { $$.terms.push_back(std::move($1)); }
  | expression PLUS operand { $$ = std::move($1); $$.terms.push_back(std::move($3)); }
;

operand:
    INTEGER { $$ = $1; }
  | NAME { $$ = std::move($1); }
;

%%

void frame::Parser::error(const location_type& loc, const std::string& message) {
    throw std::runtime_error(std::to_string(loc.begin.line) + ": " + message);
}
