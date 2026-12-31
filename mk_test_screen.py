#!/usr/bin/python

testFile = "build/testscreen.hex"
testStr = "@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\\]^_`abcdefghijklmnopqrstuvwxyz{|}~0123456789!\"#$%&'"

#print("01234567890123456789012345678901234567890123456789012345678901234567890123456789")
#print(testStr)
#exit()

with open(testFile, 'w') as f:
    for y in range(30):
        for x in range(80):
            f.write(f"{int(x/10):01X}{(y%16):01X}{ord(testStr[x%len(testStr)]):02X}\r\n")

