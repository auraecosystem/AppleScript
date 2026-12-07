use AppleScript version "2.4"

-- Arithmetic edge cases
set divisionTest to 7 / 2
set integerDivisionTest to 7 div 2
set moduloTest to 7 mod 2
set exponentTest to 2 ^ 10

-- Boolean combinations
set andTest to (true and true)
set orTest to (false or true)
set notTest to not false

-- Nested expressions
set nestedMath to (10 + 5) * 2
set nestedLogic to ((5 > 3) and (10 < 20))

-- String operations
set textA to "Apple"
set textB to "Script"
set combinedText to textA & textB

-- List operations
set numbers to {10, 20, 30, 40}
set firstNumber to item 1 of numbers
set lastNumber to item -1 of numbers
set listCount to count of numbers

-- Reference
set listReference to a reference to numbers

return {divisionTest, integerDivisionTest, moduloTest, exponentTest, nestedMath, nestedLogic, combinedText, firstNumber, lastNumber, listCount}
