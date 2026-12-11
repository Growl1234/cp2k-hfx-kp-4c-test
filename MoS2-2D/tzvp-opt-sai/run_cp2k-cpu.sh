#!/bin/bash
#SBATCH --job-name=CP2K
#SBATCH --partition=DSPRHBM
#SBATCH --mem=120G
#SBATCH --nodes=1           # Specify the number of Node(s)
#SBATCH --ntasks=1         # Specify the number of MPI Rank(s)
#SBATCH --cpus-per-task=64   # Specify the number of CPU Core(s) of each MPI Rank
#SBATCH --qos=huge-cpu      # Depending on your needs [Priority: rush-cpu > huge-cpu]

# ⚠ DO NOT modify [OMP] settings unless you know what you are doing.
export OMP_NUM_THREADS=$SLURM_CPUS_PER_TASK
export OMP_PLACES=cores
export OMP_PROC_BIND=close

# Below are executing commands
source /home/uw-1059/intel/oneapi/mkl/latest/env/vars.sh
source /home/uw-1059/cp2k-dev/install/cp2k_env

filename=MoS2-hse

if (( SLURM_NTASKS == 1 )); then
  cp2k.psmp -i "${filename}.inp" -o "${filename}.out"
else
  mpirun -np "$SLURM_NTASKS" \
    --map-by ppr:$((64/OMP_NUM_THREADS)):l3cache:pe=$OMP_NUM_THREADS \
    -mca coll_hcoll_enable 0 \
    cp2k.psmp -i "${filename}.inp" -o "${filename}.out"
fi
