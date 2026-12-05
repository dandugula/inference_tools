export PATH=$PATH:"/mnt/nfs-share-disk/homes/tpu_dandugula/tools/bin/"
export PATH="/mnt/nfs-share-disk/homes/tpu_dandugula/tools/pi-agent/bin:$PATH"
export EDITOR=/mnt/nfs-share-disk/homes/tpu_dandugula/tools/bin/nvim
export LD_PRELOAD=/mnt/nfs-share-disk/homes/tpu_dandugula/tools/tcmalloc/usr/lib/x86_64-linux-gnu/libtcmalloc_minimal.so.4.5.16
export TORCH_TPU_TIER3_COMPILATION_CACHE_ROOT="/mnt/scratch/dandugula/xla_cache/"
export XDG_CONFIG_HOME="/mnt/nfs-share-disk/homes/tpu_dandugula/dotfiles"
export XDG_DATA_HOME="/mnt/nfs-share-disk/homes/tpu_dandugula/appdata"
export ZELLIJ_CONFIG_DIR="$XDG_CONFIG_HOME/zellij"
export PI_CODING_AGENT_DIR="/mnt/nfs-share-disk/homes/tpu_dandugula/dotfiles/pi"

alias cv='cd /mnt/nfs-share-disk/homes/tpu_dandugula/code/vllm'
alias ct='cd /mnt/nfs-share-disk/homes/tpu_dandugula/code/vllm-torchtpu'
alias sv='source /mnt/nfs-share-disk/homes/tpu_dandugula/envs/vllm-torchtpu/bin/activate'
alias ss='source /mnt/nfs-share-disk/homes/tpu_dandugula/envs/startup.sh'

# Startup zoxide
eval "$(zoxide init --cmd cd bash)"
# Startup starship
eval "$(starship init bash)"
