with Ada.Characters.Handling;
with Ada.Characters.Latin_1;

package body Forecasts.Lexer is

  procedure Init_Lexer(Lexer_Instance: out Lexer_Type; Input_File_Name: in String) is
  begin
    Ada.Text_IO.Open(Lexer_Instance.Input_File, Ada.Text_IO.In_File, Input_File_Name);
    Lexer_Instance.End_Of_File_Reached := False;
    Lexer_Instance.In_Error_State := False;
  end Init_Lexer;

--##########################################################################################################################

  procedure Next_Token_For_Lexer(Lexer: in out Lexer_Type; Token: out Lexer_Token_Type) is

    Dummy_Char: constant Character := '?';

  begin

    Token.Location.Line_Number :=  Ada.Text_IO.Line(Lexer.Input_File);
    Token.Location.Column_Number :=  Ada.Text_IO.Col(Lexer.Input_File);

    if Ada.Text_IO.End_Of_File(Lexer.Input_File) then
      Lexer.End_Of_File_Reached := True;
      Token.Category := End_Of_File;
      Token.Value := Dummy_Char;

    elsif Ada.Text_IO.End_Of_Line(Lexer.Input_File) then
      Token.Category := End_Of_Line;
      Token.Value := Dummy_Char;
      Ada.Text_IO.Skip_Line(Lexer.Input_File);

    else
      Ada.Text_IO.Get(Lexer.Input_File, Token.Value);

      if Token.Value = Ada.Characters.Latin_1.Number_Sign then
        Token.Category := Number_Sign;

      elsif Token.Value = Ada.Characters.Latin_1.Left_Square_Bracket then
        Token.Category := Left_Square_Bracket;

      elsif Token.Value = Ada.Characters.Latin_1.Right_Square_Bracket then
        Token.Category := Right_Square_Bracket;

      elsif Ada.Characters.Handling.Is_Space(Token.Value) then
        Token.Category := Whitespace;

      elsif Token.Value = Ada.Characters.Latin_1.Left_Parenthesis then
        Token.Category := Left_Parenthesis;

      elsif Token.Value = Ada.Characters.Latin_1.Right_Parenthesis then
        Token.Category := Right_Parenthesis;

      elsif Ada.Characters.Handling.Is_Digit(Token.Value) then
        Token.Category := Digit;

      elsif Ada.Characters.Handling.Is_Letter(Token.Value) then
        Token.Category := Letter;

      elsif Token.Value = Ada.Characters.Latin_1.Low_Line then
        Token.Category := Low_Line;

      elsif Token.Value = Ada.Characters.Latin_1.Quotation then
        Token.Category := Quotation;

      elsif Token.Value = Ada.Characters.Latin_1.Full_Stop then
        Token.Category := Full_Stop;

      elsif Token.Value = 'x' then
        Token.Category := Cross;

      else
        Token.Category := Other;
      end if;

    end if;

  end Next_Token_For_Lexer;

--##########################################################################################################################

  procedure Next_Token_For_Parser(Lexer: in out Lexer_Type; Token: out Parser_Token_Type) is

    Current_Lexer_Token: Lexer_Token_Type;

    procedure Read_ID is
    begin
      null;
    end Read_ID;

    procedure Read_Text is
    begin
      null;
    end Read_Text;

    procedure Read_Box is
    begin
      null;
    end Read_Box;

    procedure Read_Comment is
    begin
      null;
    end Read_Comment;

----------------------------------------------------------------------------------------------------------

    procedure Lexer_Start is
    begin

      Next_Token_For_Lexer(Lexer, Current_Lexer_Token);
      Token.Location := Current_Lexer_Token.Location;

      case Current_Lexer_Token.Category is

        when Left_Square_Bracket =>
          Read_ID;
        when Whitespace | End_Of_Line =>
          Lexer_Start;
        when Quotation =>
          Read_Text;
        when Left_Parenthesis =>
          Read_Box;
        when End_Of_File =>
          Token.Category := End_Of_File;
        when Number_Sign =>
          Read_Comment;
        when others =>
          Lexer.In_Error_State := True;
          Token.Category := Error;
          Token.Value := Ada.Strings.Unbounded.To_Unbounded_String(
                  "Unexpected character: " & Current_Lexer_Token.Value);
      end case;

    end Lexer_Start;

----------------------------------------------------------------------------------------------------------

  begin

    Lexer_Start;

  end Next_Token_For_Parser;

end Forecasts.Lexer;
