#!/usr/bin/env python

import os
import argparse

def readRESPcharges(filename):
    charges = []
    i = 0
    with open(filename,'r') as f:
        lines = f.readlines()
        for line in lines:
            if "ESP restraint charges:" in line:
                break
            i = i + 1
        for line in lines[i+3:]:
            if "-----------------------------------------------------------" in line:
                break
            splitLine = line.split() 
            charges.append(splitLine[4])

    return charges

def writeMol2(charges, filename, tempFile = 'temp.txt'):
    
    with open(filename, 'r') as f:
        lines = f.readlines()
        i = 0
        start = 0
        end = 0
        for line in lines:
            if "@<TRIPOS>ATOM" in line:
                start = i + 1
            if "@<TRIPOS>BOND" in line:
                end = i
                break
            i = i + 1

        if end - start != len(charges):
            raise RuntimeError("Size of molecule in mol2 file differs from size of molecule in tcout file")

        with open(tempFile, 'w') as w:
            for line in lines[:start]:
                w.write(line)
            for line, charge in zip(lines[start:end],charges):
                oldCharge = line.split()[8]
                w.write(line.replace(oldCharge,charge))
            for line in lines[end:]:
                w.write(line)

parser = argparse.ArgumentParser()
parser.add_argument('--tcout', help='TeraChem RESP output file',type=str,required=True)
parser.add_argument('--mol2', help='mol2 file into which you want to put the charges',type=str,required=True)
args = parser.parse_args()

tempFile = "temp.txt"
charges = readRESPcharges(args.tcout)
writeMol2(charges, args.mol2, tempFile)
os.system("mv " + tempFile + " " + args.mol2)
