%option noyywrap nodefault noinput nounput yylineno never-interactive

%{
#include <charconv>
#include <cstdint>
#include <string>
#include "parser.hpp"

#define YY_DECL frame::Parser::symbol_type yylex()

static frame::Parser::location_type line_location(int line) {
    frame::Parser::location_type loc;
    loc.begin.line = loc.end.line = line;
    return loc;
}
%}

%%

[ \t\r\n]+   {}
"print"       { return frame::Parser::make_PRINT(line_location(yylineno)); }
"slot"        { return frame::Parser::make_SLOT(line_location(yylineno)); }
"change"      { return frame::Parser::make_CHANGE(line_location(yylineno)); }
"choose"      { return frame::Parser::make_CHOOSE(line_location(yylineno)); }
"cycle"       { return frame::Parser::make_CYCLE(line_location(yylineno)); }
"at"          { return frame::Parser::make_AT(line_location(yylineno)); }
"size"        { return frame::Parser::make_SIZE(line_location(yylineno)); }
","           { return frame::Parser::make_COMMA(line_location(yylineno)); }
"otherwise"   { return frame::Parser::make_OTHERWISE(line_location(yylineno)); }
"{"           { return frame::Parser::make_LBRACE(line_location(yylineno)); }
"}"           { return frame::Parser::make_RBRACE(line_location(yylineno)); }
"<"           { return frame::Parser::make_LT(line_location(yylineno)); }
"<="          { return frame::Parser::make_LE(line_location(yylineno)); }
">"           { return frame::Parser::make_GT(line_location(yylineno)); }
">="          { return frame::Parser::make_GE(line_location(yylineno)); }
"=="          { return frame::Parser::make_EQ(line_location(yylineno)); }
"&&"          { return frame::Parser::make_AND(line_location(yylineno)); }
"!="          { return frame::Parser::make_NE(line_location(yylineno)); }
"::"          { return frame::Parser::make_SEPARATOR(line_location(yylineno)); }
"["           { return frame::Parser::make_LBRACKET(line_location(yylineno)); }
"]"           { return frame::Parser::make_RBRACKET(line_location(yylineno)); }
"+"           { return frame::Parser::make_PLUS(line_location(yylineno)); }
-?[0-9]+      {
                  std::int64_t value{};
                  const auto result = std::from_chars(yytext, yytext + yyleng, value);
                  if (result.ec != std::errc{}) {
                      throw frame::Parser::syntax_error(line_location(yylineno),
                          "integer literal is out of range for signed 64-bit");
                  }
                  return frame::Parser::make_INTEGER(value, line_location(yylineno));
              }
[a-zA-Z_][a-zA-Z_0-9]* {
                  return frame::Parser::make_NAME(std::string(yytext, yyleng), line_location(yylineno));
              }
.             {
                  throw frame::Parser::syntax_error(line_location(yylineno),
                      "unexpected character");
              }
<<EOF>>       { return frame::Parser::make_END(line_location(yylineno)); }

%%
