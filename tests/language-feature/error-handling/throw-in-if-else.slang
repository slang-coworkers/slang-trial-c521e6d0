//TEST:COMPARE_COMPUTE(filecheck-buffer=CHECK):-cpu -output-using-type
//TEST:COMPARE_COMPUTE(filecheck-buffer=CHECK):-vk -output-using-type

// The `;` that ends a `throw` statement belongs to that statement, so a `throw`
// can be the then-branch of an `if` that has an `else`.

//TEST_INPUT:ubuffer(data=[0 0 0 0], stride=4):out,name=outputBuffer
RWStructuredBuffer<int> outputBuffer;

enum MyError
{
    Negative
}

int doubleNonNegative(int n) throws MyError
{
    if (n < 0)
        throw MyError.Negative;
    else
        return n * 2;
}

int doubleOrMinusOne(int n)
{
    int result;
    do
    {
        result = try doubleNonNegative(n);
    }
    catch (MyError e)
    {
        result = -1;
    }
    return result;
}

int doubleOrMinusTwo(int n)
{
    // With a `catch` in the same function, a `throw` lowers to a branch to that
    // handler instead of returning the error to the caller, so it is a separate case.
    int result;
    do
    {
        if (n < 0)
            throw MyError.Negative;
        else
            result = n * 2;
    }
    catch (MyError e)
    {
        result = -2;
    }
    return result;
}

[numthreads(1, 1, 1)]
void computeMain()
{
    // CHECK: -1
    outputBuffer[0] = doubleOrMinusOne(-3);
    // CHECK-NEXT: 10
    outputBuffer[1] = doubleOrMinusOne(5);
    // CHECK-NEXT: -2
    outputBuffer[2] = doubleOrMinusTwo(-3);
    // CHECK-NEXT: 6
    outputBuffer[3] = doubleOrMinusTwo(3);
}
