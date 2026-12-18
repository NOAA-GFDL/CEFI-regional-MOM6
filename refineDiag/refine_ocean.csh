#!/bin/csh

module unload python
module load python/3.13 esmf/8.8.1

# Drop the .nc from a name like 19930101.nc
set dateymd=${hsmdate:r}

# Ensure that the python cache and full dependency library
# are installed into this job's temporary directory.
setenv UV_CACHE_DIR "$TMPDIR/uv_cache"
setenv UV_PROJECT_ENVIRONMENT `mktemp -d "$TMPDIR/uv_venv.XXXXXX"`

# Location where the xml copied the refineDiag scripts and python project files.
set rd_dir=$NBROOTSTEM/$COMPILEEXP/refineDiag

# Sync the python project files, using exactly what's in uv.lock.
/nbhome/acr/local/bin/uv sync \
    --project "$rd_dir" \
    --no-install-project \
    --extra refinement \
    --frozen

# Begin running diagnostic script(s)
/nbhome/acr/local/bin/uv run \
    --project "$rd_dir" \
    --no-sync \
    "$rd_dir/refine_ocean_month.py" "$work/$hsmdate" "$dateymd" "$refineDiagDir"

