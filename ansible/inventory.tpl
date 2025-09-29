[proxy]
%{ for idx, ip in proxy_ips ~}
proxy-${idx + 1} ansible_host=${ip}
%{ endfor ~}

[backend]
%{ for idx, ip in backend_ips ~}
backend-${idx + 1} ansible_host=${ip}
%{ endfor ~}

[all:vars]
ansible_user=ec2-user
ansible_ssh_private_key_file=../iti-key.pem
ansible_ssh_common_args=-o StrictHostKeyChecking=no

[backend:vars]
ansible_ssh_common_args=-o ProxyCommand="ssh -W %h:%p -q ec2-user@${proxy_ips[0]} -i ../iti-key.pem -o StrictHostKeyChecking=no"