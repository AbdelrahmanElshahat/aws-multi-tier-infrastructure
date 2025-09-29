%{ for idx, ip in proxy_ips ~}
public-ip${idx + 1} ${ip}
%{ endfor ~}
%{ for idx, ip in backend_ips ~}
private-ip${idx + 1} ${ip}
%{ endfor ~}