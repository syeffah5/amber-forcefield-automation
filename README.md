# Automated Force Field Preparation for Amber MD Simulations

Automated pipeline for preparing GAFF2 force field parameters for small molecules using TeraChem and AmberTools.

## Features
- Automatic atom detection and constraint setup
- Geometry optimization with HF/6-31G*
- RESP charge fitting
- GAFF2 parameter assignment
- Complete workflow in ~2 minutes

## Requirements
- TeraChem 1.9+
- AmberTools 20+
- Python 3.x
- SLURM scheduler

## Quick Start

1. Copy your PDB file to a working directory
2. Copy the required scripts from `scripts/`
3. Submit the job:

```bash
sbatch run_auto.sh

Output Files

optimized.pdb - Optimized geometry
final.mol2 - Structure with RESP charges
final.frcmod - Force field parameters
molecule_wat.prmtop - Topology for MD
molecule_init0.rst7 - Initial coordinates

Example
See examples/test_molecule.pdb for a sample input structure.
Scripts

run_auto.sh - Main automation script
changeCharges.py - Apply RESP charges to mol2
tleap_fixed.in - Template for system preparation

Author
Solomon Effah
PhD Candidate, Computational Chemistry
Wayne State University
License
MIT License - see LICENSE file for details
