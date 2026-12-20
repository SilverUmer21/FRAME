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
%token LBRACKET "["
%token RBRACKET "]"
%token PLUS "+"
%token <std::int64_t> INTEGER "integer"
%type <frame::Print> print_statement
%type <frame::Sum> expression
%start input

%%

input:
    print_statement       { program.statements.push_back(std::move($1)); }
  | input print_statement { program.statements.push_back(std::move($2)); }
;

print_statement:
    PRINT LBRACKET expression RBRACKET { $$ = frame::Print{std::move($3)}; }
;

expression:
    INTEGER                 { $$.terms.push_back($1); }
  | expression PLUS INTEGER { $$ = std::move($1); $$.terms.push_back($3); }
;

%%

void frame::Parser::error(const location_type& loc, const std::string& message) {
    throw std::runtime_error(std::to_string(loc.begin.line) + ": " + message);
}
