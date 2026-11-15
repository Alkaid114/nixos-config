#!/usr/bin/env bash
# Written in [Amber](https://amber-lang.com/)
# version: 0.6.0-alpha
[ "$EUID" -ne 0 ] && { { command -v sudo >/dev/null 2>&1 && __sudo=sudo; } || { command -v doas >/dev/null 2>&1 && __sudo=doas; }; }
if [ -n "$ZSH_VERSION" ]; then
    EXEC_SHELL="zsh"
    IFS='.' read -A EXEC_SHELL_VERSION <<< "$ZSH_VERSION"
elif [ -n "$KSH_VERSION" ]; then
    EXEC_SHELL="ksh"
    __exec_shell_version="${.sh.version##*/}"
    IFS='.' read -a EXEC_SHELL_VERSION <<< "${__exec_shell_version%% *}"
else
    EXEC_SHELL="bash"
    EXEC_SHELL_VERSION=("${BASH_VERSINFO[0]}" "${BASH_VERSINFO[1]}" "${BASH_VERSINFO[2]}")
fi
# lowercase(text: Text)
lowercase__11_v0() {
    local text_218="${1}"
    left_comp=("${EXEC_SHELL_VERSION[@]}")
    right_comp=(4 3)
    local comp
    comp="$(
        # Compare if left array < right array
        len_comp="$( (( "${#left_comp[@]}" < "${#right_comp[@]}" )) && echo "${#left_comp[@]}"|| echo "${#right_comp[@]}")"
        for (( i=0; i<len_comp; i++ )); do
            left="${left_comp[i]?"Index out of bounds (at unknown)"}"
            right="${right_comp[i]?"Index out of bounds (at unknown)"}"
            if (( "${left}" < "${right}" )); then
                echo 1
                exit
            elif (( "${left}" > "${right}" )); then
                echo 0
                exit
            fi
        done
        (( "${#left_comp[@]}" < "${#right_comp[@]}" )) && echo 1 || echo 0
)"
    if [ "$(( $([ "_${EXEC_SHELL}" != "_bash" ]; echo $?) && comp ))" != 0 ]; then
        text_218="$(printf '%s' "${text_218}" | tr '[:upper:]' '[:lower:]')"
        __status=$?
    else
        typeset -l text_218
            text_218="${text_218}"
        __status=$?
    fi
    ret_lowercase11_v0="${text_218}"
    return 0
}

# file_exists(path: Text)
file_exists__39_v0() {
    local path_228="${1}"
    [ -f "${path_228}" ]
    __status=$?
    ret_file_exists39_v0="$(( __status == 0 ))"
    return 0
}

# env_var_test(name: Text)
env_var_test__117_v0() {
    local name_13="${1}"
    if [ "$([ "_${EXEC_SHELL}" != "_zsh" ]; echo $?)" != 0 ]; then
        [[ ! -z ${(P)name_13+z} ]]
        __status=$?
        if [ "${__status}" != 0 ]; then
            ret_env_var_test117_v0=0
            return 0
        fi
    elif [ "$([ "_${EXEC_SHELL}" != "_bash" ]; echo $?)" != 0 ]; then
        declare -p -- "${name_13}" > /dev/null 2> /dev/null
        __status=$?
        if [ "${__status}" != 0 ]; then
            ret_env_var_test117_v0=0
            return 0
        fi
    elif [ "$([ "_${EXEC_SHELL}" != "_ksh" ]; echo $?)" != 0 ]; then
        eval "[ \"\${$name_13+x}\" = x ]"
        __status=$?
        if [ "${__status}" != 0 ]; then
            ret_env_var_test117_v0=0
            return 0
        fi
    fi
    ret_env_var_test117_v0=1
    return 0
}

# env_var_get(name: Text)
env_var_get__120_v0() {
    local name_14="${1}"
    if [ "$([ "_${EXEC_SHELL}" != "_bash" ]; echo $?)" != 0 ]; then
        local command_1
        command_1="$(printf "%s
" "${!name_14}")"
        __status=$?
        if [ "${__status}" != 0 ]; then
            ret_env_var_get120_v0=''
            return "${__status}"
        fi
        ret_env_var_get120_v0="${command_1}"
        return 0
    elif [ "$([ "_${EXEC_SHELL}" != "_zsh" ]; echo $?)" != 0 ]; then
        local command_2
        command_2="$(printf "%s
" "${(P)name_14}")"
        __status=$?
        if [ "${__status}" != 0 ]; then
            ret_env_var_get120_v0=''
            return "${__status}"
        fi
        ret_env_var_get120_v0="${command_2}"
        return 0
    elif [ "$([ "_${EXEC_SHELL}" != "_ksh" ]; echo $?)" != 0 ]; then
        local command_3
        command_3="$(eval "echo \${$name_14}")"
        __status=$?
        if [ "${__status}" != 0 ]; then
            ret_env_var_get120_v0=''
            return "${__status}"
        fi
        ret_env_var_get120_v0="${command_3}"
        return 0
    fi
}

# input_confirm(prompt: Text, default_yes: Bool)
input_confirm__125_v0() {
    local prompt_215="${1}"
    local default_yes_216="${2}"
    local choice_default_217
    choice_default_217="$(if [ "${default_yes_216}" != 0 ]; then echo " [\\x1b[1mY/\\x1b[0mn]"; else echo " [y/\\x1b[1mN\\x1b[0m]"; fi)"
    printf "\x1b[1m${prompt_215}\x1b[0m${choice_default_217}"
    __status=$?
    if [ "$([ "_${EXEC_SHELL}" != "_zsh" ]; echo $?)" != 0 ]; then
        read -k 1 -u 0 -s || read -k 1 -u 0 -s < /dev/tty
        __status=$?
    elif [ "$([ "_${EXEC_SHELL}" != "_bash" ]; echo $?)" != 0 ]; then
        read -s -n 1 || read -s -n 1 < /dev/tty
        __status=$?
    elif [ "$([ "_${EXEC_SHELL}" != "_ksh" ]; echo $?)" != 0 ]; then
        read -n 1 || read -n 1 < /dev/tty
        __status=$?
    fi
    printf "
"
    __status=$?
    local command_4
    command_4="$(printf '%s
' $REPLY)"
    __status=$?
    lowercase__11_v0 "${command_4}"
    local result_219="${ret_lowercase11_v0}"
    ret_input_confirm125_v0="$(( $([ "_${result_219}" != "_y" ]; echo $?) || $(( $([ "_${result_219}" != "_" ]; echo $?) && default_yes_216 )) ))"
    return 0
}

# printf(format: Text, args: [Text])
printf__128_v0() {
    local format_145="${1}"
    local args_146=("${!2}")
    args_146=("${format_145}" "${args_146[@]}")
    __status=$?
    printf "${args_146[@]}"
    __status=$?
}

# printf(format: Text, args: [])
printf__128_v1() {
    local format_213="${1}"
    local args_214=("${!2}")
    args_214=("${format_213}" "${args_214[@]}")
    __status=$?
    printf "${args_214[@]}"
    __status=$?
}

# Regenerate with `make script` (amber build scripts/ops.ab scripts/ops.sh).
# helpers
# getenv(name: Text, fallback: Text)
getenv__162_v0() {
    local name_11="${1}"
    local fallback_12="${2}"
    env_var_test__117_v0 "${name_11}"
    local ret_env_var_test117_v0__9_8="${ret_env_var_test117_v0}"
    if [ "${ret_env_var_test117_v0__9_8}" != 0 ]; then
        env_var_get__120_v0 "${name_11}"
        __status=$?
        local value_15="${ret_env_var_get120_v0}"
        local __length_5="${value_15}"
        if [ "$(( ${#__length_5} > 0 ))" != 0 ]; then
            ret_getenv162_v0="${value_15}"
            return 0
        fi
    fi
    ret_getenv162_v0="${fallback_12}"
    return 0
}

# arg_or(index: Int, fallback: Text, all_args: [Text])
arg_or__163_v0() {
    local index_23="${1}"
    local fallback_24="${2}"
    local all_args_25=("${!3}")
    local __length_6=("${all_args_25[@]}")
    if [ "$(( index_23 < ${#__length_6[@]} ))" != 0 ]; then
        ret_arg_or163_v0="${all_args_25[${index_23}]?"Index out of bounds (at scripts/ops.ab:20:25)"}"
        return 0
    fi
    ret_arg_or163_v0="${fallback_24}"
    return 0
}

# err(message: Text)
err__164_v0() {
    local message_155="${1}"
    printf "\x1b[31mERROR: %s\x1b[0m
" "${message_155}" >&2
    __status=$?
}

# die(message: Text)
die__165_v0() {
    local message_154="${1}"
    err__164_v0 "${message_154}"
    exit 1
}

# mounted(mnt: Text)
mounted__166_v0() {
    local mnt_210="${1}"
    findmnt "${mnt_210}" > /dev/null 2>&1
    __status=$?
    ret_mounted166_v0="$(( __status == 0 ))"
    return 0
}

# mount & hardware checks
# target_root(mnt: Text)
target_root__167_v0() {
    local mnt_209="${1}"
    mounted__166_v0 "${mnt_209}"
    local ret_mounted166_v0__42_12="${ret_mounted166_v0}"
    if [ "$(( ! ret_mounted166_v0__42_12 ))" != 0 ]; then
        die__165_v0 "${mnt_209} is not a mount point. Mount your root partition to ${mnt_209} first."
    fi
    local command_7
    command_7="$(findmnt -o FSTYPE -n "${mnt_209}")"
    __status=$?
    local fstype_211="${command_7}"
    if [ "$([ "_${fstype_211}" != "_tmpfs" ]; echo $?)" != 0 ]; then
        die__165_v0 "${mnt_209} is tmpfs (livecd root), not your target root. Mount your root partition first."
    fi
}

# confirm_mounts(mnt: Text)
confirm_mounts__168_v0() {
    local mnt_208="${1}"
    target_root__167_v0 "${mnt_208}"
    local array_8=("${mnt_208}")
    printf__128_v0 "
Mounts under %s:
" array_8[@]
    findmnt -R "${mnt_208}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        ret_confirm_mounts168_v0=''
        return "${__status}"
    fi
    local command_9
    command_9="$(findmnt -R "${mnt_208}" -o SOURCE -n | sort -u | xargs -r lsblk -ndo PKNAME 2>/dev/null | sort -u)"
    __status=$?
    local disks_212="${command_9}"
    local __length_10="${disks_212}"
    if [ "$(( ${#__length_10} > 0 ))" != 0 ]; then
        local array_11=()
        printf__128_v1 "
Disk info for mounted devices:
" array_11[@]
        sudo lsblk -o NAME,MODEL,SIZE,TYPE,FSTYPE,MOUNTPOINT ${disks_212}
        __status=$?
        if [ "${__status}" != 0 ]; then
            ret_confirm_mounts168_v0=''
            return "${__status}"
        fi
    fi
    local array_12=()
    printf__128_v1 "
" array_12[@]
    input_confirm__125_v0 "Confirm mounts are correct and continue?" 0
    local ret_input_confirm125_v0__64_12="${ret_input_confirm125_v0}"
    if [ "$(( ! ret_input_confirm125_v0__64_12 ))" != 0 ]; then
        local array_13=()
        printf__128_v1 "Aborted.
" array_13[@]
        exit 1
    fi
}

# check_hardware(mnt: Text, host: Text, repo_root: Text)
check_hardware__169_v0() {
    local mnt_225="${1}"
    local host_226="${2}"
    local repo_root_227="${3}"
    target_root__167_v0 "${mnt_225}"
    file_exists__39_v0 "${repo_root_227}/hosts/${host_226}/.hardware-generated"
    local ret_file_exists39_v0__72_12="${ret_file_exists39_v0}"
    if [ "$(( ! ret_file_exists39_v0__72_12 ))" != 0 ]; then
        die__165_v0 "Run 'gen-hardware' first to generate hardware configuration for this host."
    fi
}

# commands
# copy_flake(repo_root: Text, mnt: Text)
copy_flake__170_v0() {
    local repo_root_158="${1}"
    local mnt_159="${2}"
    sudo mkdir -p "${mnt_159}/etc/nixos"
    __status=$?
    if [ "${__status}" != 0 ]; then
        ret_copy_flake170_v0=''
        return "${__status}"
    fi
    sudo rsync -a --delete --exclude=.git --exclude=result --exclude=.direnv --exclude=.hardware-generated "${repo_root_158}/" "${mnt_159}/etc/nixos/"
    __status=$?
    if [ "${__status}" != 0 ]; then
        ret_copy_flake170_v0=''
        return "${__status}"
    fi
}

# gen_hardware(mnt: Text, host: Text, repo_root: Text)
gen_hardware__171_v0() {
    local mnt_205="${1}"
    local host_206="${2}"
    local repo_root_207="${3}"
    confirm_mounts__168_v0 "${mnt_205}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        ret_gen_hardware171_v0=''
        return "${__status}"
    fi
    rm -f "${repo_root_207}/hosts/${host_206}/.hardware-generated"
    __status=$?
    if [ "${__status}" != 0 ]; then
        ret_gen_hardware171_v0=''
        return "${__status}"
    fi
    sudo nixos-generate-config --root "${mnt_205}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        ret_gen_hardware171_v0=''
        return "${__status}"
    fi
    sudo cat "${mnt_205}/etc/nixos/hardware-configuration.nix" > "${repo_root_207}/hosts/${host_206}/hardware-configuration.nix"
    __status=$?
    if [ "${__status}" != 0 ]; then
        ret_gen_hardware171_v0=''
        return "${__status}"
    fi
    touch "${repo_root_207}/hosts/${host_206}/.hardware-generated"
    __status=$?
    if [ "${__status}" != 0 ]; then
        ret_gen_hardware171_v0=''
        return "${__status}"
    fi
}

# install(mnt: Text, host: Text, repo_root: Text)
install__172_v0() {
    local mnt_232="${1}"
    local host_233="${2}"
    local repo_root_234="${3}"
    check_hardware__169_v0 "${mnt_232}" "${host_233}" "${repo_root_234}"
    confirm_mounts__168_v0 "${mnt_232}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        ret_install172_v0=''
        return "${__status}"
    fi
    copy_flake__170_v0 "${repo_root_234}" "${mnt_232}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        ret_install172_v0=''
        return "${__status}"
    fi
    file_exists__39_v0 "${mnt_232}/etc/nixos/flake.nix"
    local ret_file_exists39_v0__96_12="${ret_file_exists39_v0}"
    if [ "$(( ! ret_file_exists39_v0__96_12 ))" != 0 ]; then
        die__165_v0 "flake.nix not found at ${mnt_232}/etc/nixos/. copy-flake may have failed."
    fi
    sudo nixos-install --root "${mnt_232}" --flake "${mnt_232}/etc/nixos#${host_233}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        ret_install172_v0=''
        return "${__status}"
    fi
}

# usage
# usage_section(title: Text)
usage_section__173_v0() {
    local title_147="${1}"
    local array_14=("${title_147}")
    printf__128_v0 "
\\x1b[1m%s\\x1b[0m
" array_14[@]
}

# usage_entry(name: Text, desc: Text)
usage_entry__174_v0() {
    local name_148="${1}"
    local desc_149="${2}"
    local array_15=("${name_148}" "${desc_149}")
    printf__128_v0 "  \\x1b[36m%-14s\\x1b[0m %s
" array_15[@]
}

# usage(self: Text, host: Text, user: Text, mnt: Text)
usage__175_v0() {
    local self_141="${1}"
    local host_142="${2}"
    local user_143="${3}"
    local mnt_144="${4}"
    local array_16=("${self_141}")
    printf__128_v0 "Usage: %s <command> [args]
" array_16[@]
    usage_section__173_v0 "NixOS"
    usage_entry__174_v0 "switch" "rebuild & switch to new generation"
    usage_entry__174_v0 "test" "build but don't switch (activates in memory)"
    usage_entry__174_v0 "boot" "rebuild & set as boot default"
    usage_section__173_v0 "Home Manager"
    usage_entry__174_v0 "switch-hm" "rebuild home-manager"
    usage_entry__174_v0 "test-hm" "build & activate for current session only"
    usage_entry__174_v0 "build-hm" "build without activating"
    usage_section__173_v0 "Flake Management"
    usage_entry__174_v0 "update" "update all flake inputs"
    usage_entry__174_v0 "update-input" "update a specific input (usage: ""${self_141}"" update-input <name>)"
    usage_entry__174_v0 "format" "format all .nix files"
    usage_entry__174_v0 "check" "evaluate flake & check for errors"
    usage_entry__174_v0 "show" "show flake outputs"
    usage_section__173_v0 "Store Maintenance"
    usage_entry__174_v0 "gc" "garbage collect old generations"
    usage_entry__174_v0 "optimise" "deduplicate nix store"
    usage_section__173_v0 "LiveCD Deployment"
    usage_entry__174_v0 "copy-flake" "copy flake to target (exclude .git, result, .direnv)"
    usage_entry__174_v0 "gen-hardware" "generate hardware-config & write into this flake"
    usage_entry__174_v0 "check-hardware" "verify mounts and hardware-config presence"
    usage_entry__174_v0 "confirm-mounts" "verify mounts and confirm before continuing"
    usage_entry__174_v0 "install" "check, confirm, copy, then install (run after gen-hardware)"
    usage_section__173_v0 "Utility"
    usage_entry__174_v0 "help" "show this help"
    local array_17=("${host_142}" "${user_143}" "${mnt_144}")
    printf__128_v0 "
Environment variables: FLAKE (default: .), HOST (default: %s),
USER (default: %s), MNT (default: %s)
" array_17[@]
}

typeset -r args_3=("$0" "$@")
getenv__162_v0 "FLAKE" "."
flake_16="${ret_getenv162_v0}"
getenv__162_v0 "HOST" "asus-tx5pro"
host_17="${ret_getenv162_v0}"
getenv__162_v0 "USER" "alkaid"
user_18="${ret_getenv162_v0}"
getenv__162_v0 "MNT" "/mnt"
mnt_19="${ret_getenv162_v0}"
arg_or__163_v0 1 "" args_3[@]
cmd_26="${ret_arg_or163_v0}"
command_19="$(basename "${args_3[0]?"Index out of bounds (at scripts/ops.ab:155:42)"}")"
__status=$?
self_27="${command_19}"
command_20="$(dirname "${args_3[0]?"Index out of bounds (at scripts/ops.ab:156:47)"}")"
__status=$?
script_dir_28="${command_20}"
cd "${script_dir_28}/.."
__status=$?
repo_root_29="$PWD"
if [ "$([ "_${cmd_26}" != "_" ]; echo $?)" != 0 ]; then
    usage__175_v0 "${self_27}" "${host_17}" "${user_18}" "${mnt_19}"
    exit 1
elif [ "$(( $(( $([ "_${cmd_26}" != "_help" ]; echo $?) || $([ "_${cmd_26}" != "_-h" ]; echo $?) )) || $([ "_${cmd_26}" != "_--help" ]; echo $?) ))" != 0 ]; then
    usage__175_v0 "${self_27}" "${host_17}" "${user_18}" "${mnt_19}"
elif [ "$([ "_${cmd_26}" != "_switch" ]; echo $?)" != 0 ]; then
    sudo nixos-rebuild switch --flake "${flake_16}#${host_17}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
elif [ "$([ "_${cmd_26}" != "_test" ]; echo $?)" != 0 ]; then
    sudo nixos-rebuild test --flake "${flake_16}#${host_17}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
elif [ "$([ "_${cmd_26}" != "_boot" ]; echo $?)" != 0 ]; then
    sudo nixos-rebuild boot --flake "${flake_16}#${host_17}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
elif [ "$([ "_${cmd_26}" != "_switch-hm" ]; echo $?)" != 0 ]; then
    home-manager switch --flake "${flake_16}#${user_18}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
elif [ "$([ "_${cmd_26}" != "_test-hm" ]; echo $?)" != 0 ]; then
    home-manager test --flake "${flake_16}#${user_18}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
elif [ "$([ "_${cmd_26}" != "_build-hm" ]; echo $?)" != 0 ]; then
    home-manager build --flake "${flake_16}#${user_18}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
elif [ "$([ "_${cmd_26}" != "_update" ]; echo $?)" != 0 ]; then
    nix flake update --flake "${flake_16}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
elif [ "$([ "_${cmd_26}" != "_update-input" ]; echo $?)" != 0 ]; then
    arg_or__163_v0 2 "" args_3[@]
    input_150="${ret_arg_or163_v0}"
    if [ "$([ "_${input_150}" != "_" ]; echo $?)" != 0 ]; then
        die__165_v0 "update-input requires a name argument (usage: ${self_27} update-input <name>)"
    fi
    nix flake update --flake "${flake_16}" --update-input "${input_150}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
elif [ "$([ "_${cmd_26}" != "_format" ]; echo $?)" != 0 ]; then
    nix fmt "${flake_16}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
elif [ "$([ "_${cmd_26}" != "_check" ]; echo $?)" != 0 ]; then
    nix flake check "${flake_16}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
elif [ "$([ "_${cmd_26}" != "_show" ]; echo $?)" != 0 ]; then
    nix flake show "${flake_16}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
elif [ "$([ "_${cmd_26}" != "_gc" ]; echo $?)" != 0 ]; then
    sudo nix-collect-garbage -d
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
    nix-collect-garbage -d
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
elif [ "$([ "_${cmd_26}" != "_optimise" ]; echo $?)" != 0 ]; then
    nix store optimise
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
elif [ "$([ "_${cmd_26}" != "_copy-flake" ]; echo $?)" != 0 ]; then
    copy_flake__170_v0 "${repo_root_29}" "${mnt_19}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
elif [ "$([ "_${cmd_26}" != "_gen-hardware" ]; echo $?)" != 0 ]; then
    gen_hardware__171_v0 "${mnt_19}" "${host_17}" "${repo_root_29}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
elif [ "$([ "_${cmd_26}" != "_check-hardware" ]; echo $?)" != 0 ]; then
    check_hardware__169_v0 "${mnt_19}" "${host_17}" "${repo_root_29}"
elif [ "$([ "_${cmd_26}" != "_confirm-mounts" ]; echo $?)" != 0 ]; then
    confirm_mounts__168_v0 "${mnt_19}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
elif [ "$([ "_${cmd_26}" != "_install" ]; echo $?)" != 0 ]; then
    install__172_v0 "${mnt_19}" "${host_17}" "${repo_root_29}"
    __status=$?
    if [ "${__status}" != 0 ]; then
        exit "${__status}"
    fi
else
    err__164_v0 "unknown command: ${cmd_26}"
    array_22=()
    printf__128_v1 "
" array_22[@]
    usage__175_v0 "${self_27}" "${host_17}" "${user_18}" "${mnt_19}"
    exit 1
fi
