#!/usr/bin/python

testFile = "testscreen.hex"
testStr = "The quick brown fox jumps over the lazy dog 0123456789."

with open(testFile, 'w') as f:
    for x in range(4096):
        f.write(f"{ord(testStr[x%len(testStr)]):04X}\r\n")

