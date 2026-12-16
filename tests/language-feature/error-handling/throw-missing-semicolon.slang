//DIAGNOSTIC_TEST:SIMPLE(diag=CHECK):

// A `throw` statement must end with `;`, like `return`, `break`, `continue` and
// expression statements.

enum MyError
{
    Negative
}

int beforeNextStatement(int n) throws MyError
{
    if (n < 0)
        throw MyError.Negative
    return n;
/*CHECK:
    ^^^^^^ unexpected token
    ^^^^^^ unexpected identifier, expected ';'
*/
}

int beforeElse(int n) throws MyError
{
    if (n < 0) throw MyError.Negative else return n;
/*CHECK:
                                      ^^^^ unexpected token
                                      ^^^^ unexpected identifier, expected ';'
*/
}

int beforeClosingBrace(int n) throws MyError
{
    if (n < 0) { throw MyError.Negative }
/*CHECK:
                                        ^ unexpected token
                                        ^ unexpected '}', expected ';'
*/
    return n;
}
