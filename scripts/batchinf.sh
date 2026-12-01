# Set up volumes
BASEDIR="/storage1/fs1/michael.landis/Active/hawaiian_simulations"
LSF_DOCKER_VOLUMES="${BASEDIR}:${BASEDIR}"
JOBDIR="${BASEDIR}/joblogs"


MODEL_TYPES=("M0" "M1")
SIM_TYPES=("young" "old")

#SIM_TYPE="young"; MODEL_TYPE="M0"
#SIM_TYPE="old";   MODEL_TYPE="M0"
#SIM_TYPE="young"; MODEL_TYPE="M1"
#SIM_TYPE="old";   MODEL_TYPE="M1"

# Create a list of sims to run (numbers)
START_IDX=1
END_IDX=1
if [ -n "$1" ] && [ ! -n "$2" ]; then
    START_IDX=1
    END_IDX=$1
fi

if [ -n "$1" ] && [ -n "$2" ]; then
    START_IDX=$1
    END_IDX=$2
fi

# get user/group for job submission
RUN_GROUP=${USER}

# Create a list of infs to run (numbers)
RUN_LIST=$(seq $START_IDX $END_IDX)

# Create and run a job for each sim
for i in ${RUN_LIST[@]}
do
    for MODEL_TYPE in ${MODEL_TYPES[@]}
    do
        for SIM_TYPE in ${SIM_TYPES[@]}
        do
            # check sim files exist
            #TREE_FILE="${BASEDIR}/experiment1/sim_data/sample${i}.tre"
            TREE_FILE="${BASEDIR}/input/${SIM_TYPE}/sample${i}.tre"
            if  [ ! -f ${TREE_FILE} ]; then
                continue
            fi
            echo "Submitting sim idx ${i} for ${MODEL_TYPE} ${SIM_TYPE}"
            bsub -G compute-michael.landis \
              -g /${RUN_GROUP} \
              -cwd ${BASEDIR}/ \
              -o $JOBDIR/$i.inf.${MODEL_TYPE}.${SIM_TYPE}.stdout.txt \
              -J INF_${i}_${MODEL_TYPE}_${SIM_TYPE} \
              -q general \
              -n 4 -M 16GB -R "rusage [mem=16GB] span[hosts=1]" \
              -a 'docker(sswiston/phylo_docker:full_amd64)' /bin/bash ${BASEDIR}/scripts/inf_one.sh ${i} ${MODEL_TYPE} ${SIM_TYPE}
        done
    done
done
