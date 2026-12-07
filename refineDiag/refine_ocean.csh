#!/bin/csh

module unload python
module load python/3.13 esmf/8.8.1

# Drop the .nc from a name like 19930101.nc
set dateymd=${hsmdate:r}

# Alternative to clone CEFI-regional-MOM6 to get the refineDiag scripts
# set rd_dir=$work/refineDiag
# if ( ! -d $rd_dir) mkdir $rd_dir
# cd $rd_dir
# git clone --depth 1 --single-branch --branch main git@github.com:NOAA-GFDL/CEFI-regional-MOM6.git
# cd CEFI-regional-MOM6/refineDiag

set rd_dir=$NBROOTSTEM/$COMPILEEXP/refineDiag

/nbhome/acr/local/bin/uv \
    --cache-dir $TMPDIR/uv_cache \
    run \
    --project $rd_dir \
    --no-install-project \
    --extra refinement \
    --frozen \
    $rd_dir/refine_ocean_month.py $work/$hsmdate $dateymd $refineDiagDir

