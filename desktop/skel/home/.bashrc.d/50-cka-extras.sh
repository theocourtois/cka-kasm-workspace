# ---------------------------------------------------------------------------
# NOT part of the real exam image - convenience shortcuts that most people add
# themselves during the first minute of the exam. Delete this file if you want
# to practise without them.
# ---------------------------------------------------------------------------
export do='--dry-run=client -o yaml'
export now='--force --grace-period=0'

alias kn='kubectl config set-context --current --namespace'
alias kc='kubectl config use-context'
alias kgp='kubectl get pods -o wide'
alias kgn='kubectl get nodes -o wide'
