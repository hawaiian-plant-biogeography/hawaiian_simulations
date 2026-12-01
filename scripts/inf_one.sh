# Run startup script that sets path variables
RB_EXEC="rb"

# check if running inside Docker
if [ -f "/start.sh" ]; then
    echo "Setting up Docker container"
    RB_EXEC="rb"
    source /start.sh
fi

# pass random sim/seed index as argument
S_IDX=$1
MODEL_TYPE=$2
SIM_TYPE=$3
#if [ -n "${LSB_JOBNAME}" ]; then
#    S_IDX=${LSB_JOBNAME}
#fi

# Recording date and time of inference
echo "Performing inference $S_IDX for ${MODEL_TYPE} ${SIM_TYPE}"
NOW=$( date '+%F_%H:%M:%S' )
echo $NOW

# Run .Rev script to do inference on the simulation s_idx
echo "Running inference script"
RB_CMD="s_idx=${S_IDX};model_type=\"${MODEL_TYPE}\";sim_type=\"${SIM_TYPE}\";exp_path=\"/storage1/fs1/michael.landis/Active/hawaiian_simulations/experiment1/\";source(\"/storage1/fs1/michael.landis/Active/hawaiian_simulations/scripts/rev_scripts/inf.Rev\");"
#RB_CMD="s_idx=${S_IDX};model_type=\"${MODEL_TYPE}\";sim_type=\"${SIM_TYPE}\";exp_path=\"./experiment1/\";source(\"./scripts/rev_scripts/inf.Rev\");"
echo $RB_CMD
echo ${RB_CMD} | ${RB_EXEC}
