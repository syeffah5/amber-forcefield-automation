#!/bin/bash
#SBATCH --job-name=FF_AUTO
#SBATCH -q express
#SBATCH -p earwp
#SBATCH -N 1
#SBATCH -n 3
#SBATCH --mem=10G
#SBATCH --gres=gpu:1
#SBATCH -t 2:0:0

module load Terachem/1.9.1-2023
module load Amber/20-cuda-11

# Auto-detect atom counts
TOTAL_ATOMS=$(grep -c "^ATOM" 1.pdb)
echo "Total atoms detected: $TOTAL_ATOMS"

# Count heavy atoms (non-hydrogens)
# Look for atoms with H in column 3 (atom name)
HYDROGEN_COUNT=$(grep "^ATOM" 1.pdb | awk '$3 ~ /^H[0-9]/ {print}' | wc -l)
HEAVY_ATOMS=$((TOTAL_ATOMS - HYDROGEN_COUNT))
echo "Heavy atoms: $HEAVY_ATOMS"
echo "Hydrogens: $HYDROGEN_COUNT"

# Step 1: Optimization with constraints on heavy atoms
cat > opt.in << EOF
method               hf
basis                6-31g*
coordinates          1.pdb
charge               0
threall              1e-14
convthre             1e-6
precision            double
run                  minimize
min_coordinates      cartesian

\$constraints
EOF

# Add constraints for heavy atoms only
for i in $(seq 1 $HEAVY_ATOMS); do
    echo "atom $i" >> opt.in
done
echo "\$end" >> opt.in

terachem opt.in 1> opt.out 2> opt.err

# Extract optimized structure
SCRATCH_DIR=$(ls -d scr.* | head -1)
grep "^ATOM" ${SCRATCH_DIR}/optim.pdb | head -${TOTAL_ATOMS} > optimized.pdb
echo "TER" >> optimized.pdb
echo "END" >> optimized.pdb

# Step 2: RESP
cat > resp.in << EOF
method               hf
basis                6-31g*
coordinates          optimized.pdb
charge               0
threall              1e-14
convthre             1e-6
precision            double
resp                 yes
EOF

terachem resp.in 1> resp.out 2> resp.err

# Step 3: Process with Amber
antechamber -i optimized.pdb -fi pdb -o final.mol2 -fo mol2 -pf y
python changeCharges.py --tcout resp.out --mol2 final.mol2
parmchk2 -i final.mol2 -o final.frcmod -f mol2 -s 2 -a Y -w Y

echo "Complete! Files: optimized.pdb, final.mol2, final.frcmod"
echo "Missing parameters:"
grep " 0.000 " final.frcmod
