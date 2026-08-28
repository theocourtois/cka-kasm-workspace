# ---------------------------------------------------------------------------
# Shell defaults that are already in place when a CKA exam session starts.
# ---------------------------------------------------------------------------

# kubectl completion and the `k` alias are pre-configured on the exam terminal.
source /usr/share/bash-completion/bash_completion 2>/dev/null || true
source <(kubectl completion bash)
alias k=kubectl
complete -o default -F __start_kubectl k

# The exam prompt is `candidate@<node>`. Every task starts on the base node and
# you `ssh` to a cluster node when the question tells you to.
export PS1='\[\e[1;32m\]candidate@\h\[\e[0m\]:\[\e[1;34m\]\w\[\e[0m\]\$ '

export ETCDCTL_API=3

export EDITOR=vim
export KUBE_EDITOR=vim

# History behaves like a normal Ubuntu shell, kept large so you can replay what
# you typed while practising.
export HISTSIZE=10000
export HISTFILESIZE=20000
shopt -s histappend
