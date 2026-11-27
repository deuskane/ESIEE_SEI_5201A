#!/bin/bash
#-----------------------------------------------------------------------------
# Initialization of a labo (labo03 to labo07) : the sources of the previous
# labo are copied, so each labo starts from the work of the previous one.
#   * asylum-soc-picosoc     : the SoC (cloned by labo02/init.sh)
#   * asylum-processor-WardRV : the CPU, from labo04 (cloned at the tag of the
#                               version used by the SoC if the previous labo
#                               has no copy)
# FuseSoC libraries of the SoC (fusesoc.conf of asylum-soc-picosoc) : the SoC,
# the CPU copy (it replaces the same version of asylum-cores) and the Safety
# Package of labo02.
#-----------------------------------------------------------------------------

function init_main()
{
    local work_repo=asylum-soc-picosoc
    local cpu_repo=asylum-processor-WardRV
    local cpu_tag=asylum-processor-WardRV-1.5.0
    local git_url="https://github.com/deuskane"

    # Header
    echo "--------------------------------------------------"
    echo "Run initialization script for $(basename ${PWD})"
    echo "--------------------------------------------------"

    # Get Repository
    if test -d ${work_repo};
    then
	echo "Directory \"${work_repo}\" exists, exit the script"
	return
    fi

    # Get current dir
    dirname_current=$(basename "$PWD")
    dirname_current_prefix=${dirname_current//[0-9]/}
    dirname_current_number=$(echo $dirname_current | grep -oE '[0-9]+')

    # Get previous dir
    dirname_previous_number=$(printf "%02d" $((10#$dirname_current_number - 1)))
    dirname_previous="${dirname_current_prefix}${dirname_previous_number}"

    # SoC of the previous labo
    cp -r ../${dirname_previous}/${work_repo} .

    # CPU : copy of the previous labo, else (labo04) a clone at the tag
    if test -d ../${dirname_previous}/${cpu_repo};
    then
	cp -r ../${dirname_previous}/${cpu_repo} .
    elif test $((10#$dirname_current_number)) -ge 4;
    then
	git clone --branch ${cpu_tag} ${git_url}/${cpu_repo}.git
    fi

    # Libraries of the SoC
    cd ${work_repo}
    rm -f fusesoc.conf
    fusesoc library add local .
    if test -d ../${cpu_repo};
    then
	fusesoc library add cpu ../${cpu_repo}
    fi
    if test -d ../../labo02/safety_pkg;
    then
	fusesoc library add safety ../../labo02/safety_pkg
    fi

    # Clean
    make clean

    # Check Core list
    make info

    echo ""
    echo "Initialization complete"
    echo ""
}

init_main $*
