#!/usr/bin/env bash

set -euf -o pipefail


%{ if pre_bootstrap_script != "" ~}
${pre_bootstrap_script}

%{ endif ~}
# Bootstrap and join the cluster
# `--apiserver-endpoint` and `--b64-cluster-ca` are optional
/etc/eks/bootstrap.sh \
    ${bootstrap_extra_args} \
    --kubelet-extra-args "${kubelet_extra_args}" \
    '${cluster_name}'
