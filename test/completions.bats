#!/usr/bin/env bats

run_completion() {
  local _shell="${1}"
  local _nb_dir="${BATS_TEST_TMPDIR}/${2}"
  mkdir -p "${_nb_dir}"

  run "${_shell}" -f -c '
    nb() {
      case "${1}" in
        env)
          printf "NB_DIR=%s\n" "${_fixture_dir}"
          if [[ -n "${_directory_tool}" ]]; then
            printf "NB_DIRECTORY_TOOL=%s\n" "${_directory_tool}"
          fi
          ;;
        subcommands) printf "list\n" ;;
        notebooks) printf "work\n" ;;
      esac
    }

    _fixture_dir="${2}"
    _directory_tool="${3}"
    if [[ "${0}" == "bash" ]]; then
      source "${1}"
      COMP_WORDS=(nb "")
      COMP_CWORD=1
      _nb_subcommands && printf "%s\n" "${COMPREPLY[@]}"
    else
      compadd() {
        shift
        printf "%s\n" "${@}"
      }
      source "${1}"
    fi
  ' "${_shell}" "${BATS_TEST_DIRNAME}/../etc/nb-completion.${_shell}" \
    "${_nb_dir}" "${3}"

  [[ "${status}" -eq 0 ]]
  [[ "${output}" == $'list\nwork:list' ]]
  [[ -f "${_nb_dir}/.cache/nb-completion-cache-v2" ]]
}

@test "Bash completion ignores NB_DIRECTORY_TOOL." {
  run_completion bash "notebook directory" yazi
}

@test "Bash completion preserves equals signs in NB_DIR." {
  run_completion bash "notebook = directory" ""
}

@test "Zsh completion ignores NB_DIRECTORY_TOOL." {
  command -v zsh >/dev/null || skip "zsh is unavailable"
  run_completion zsh "notebook directory" yazi
}

@test "Zsh completion preserves equals signs in NB_DIR." {
  command -v zsh >/dev/null || skip "zsh is unavailable"
  run_completion zsh "notebook = directory" ""
}
