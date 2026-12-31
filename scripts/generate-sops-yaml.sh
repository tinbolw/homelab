#!/bin/bash
set -eu

declare -A user_keys=(["theearth"]="age1pq1vs3t52hnq573jtgnar8z0vgk6ha5p57tnfjwdy96x6pj8xyt0appfpph4df4x30h6x9h2qaum64zz6mc537hsy8u8wac67jd73m2lmfrskch22f3kv0cr9s4yfjx6qcpjkll5qmz670pqcg8jrzg9acnnfnerppcq72jw3emh5psc3gyrn94wvn9z7cl99ejqvjp4gv6pfjvtfx7rp8w65n9xxdnt08k0gtv5al5hzps62su8d4rcd88p25ztn37ss2mmsy5q4mxf3nvtat95nqq03p4jcez0rsrnuwkhdmm2sz9wc0lxhrql6em3ezpzdypgjn2qucm6f9pg4wzp9eesqxp387f98zmjkru2lryxpjh00y0vg6f9wzek92und969rcm9ccqgdnrlp5qa7aqdmpnz2n8jl39v9vh7auc6s67vqxzca9z3nt2wy7g7jp5z2d46hrxrlqkth00rv3ncjflf63ws4zyzj5p0nhu5m0l7gpjpsj5nkcpqhncqlaavzqxu5kzff2ycvtpv64m0ktw2t6wdgj5j5r3qypp3hsknfgkhq4m5krsrs6a9pgtl2y4d46gefjmj2arkqv4j47zc08u2zk793hn8fxtfknvg6eg9d9gn6q0rjlvlwkzxx9duxq33rgjg6mccgvrss8yp7wgprjnlprceuqawr3ypqu44se455vnq0esxdv6zc7l323632c6v423yfqmthqags0c6cn34uzhsztkxf8nwnud4grs6daa8yxq8wjqsmupyvwhk3aqgsretwrwnjcql5cn44rk2g4dxg85fc5nlejhf2exqd2mqc883t8ysgvkj2vguhj2ts6653q4l90yzdf5z3kgfutvkgrmcz3cy2uxaq6jckaj0gcf5um633etrjhfl2fjcw7yj03jv37qe9h3v7vyngrv446czg0gcv49wc54adpvkwvzzzmrx5df32ergu0puawwxu26crxv4993rh8lcqad5zktd52wkt2njwfhjc3w4jlf2znue2vzfvez3leqsvav4p8tc45kkccln4e2d2jtz6wa5hqpx3c58ugwp3uvaem530uhx5a2jp7zpu6z63x9s3tvjehhpy4crpzgpxe74q9pe5qqj63xqqarsvd3u3dgmqjh9rgkfdknhffn2j080w4xj5yepa0ffhm7wgjgzkszmfzt9djuvpy3rvh28gqt75tc7266am5rpnaph236dz33s7z9qty3zuquyx6n0e8s4qm8gcxrdpg0q24290wmny49jpgv2smz8rr7wa95f8v8pg0ryj6awk92h7vmjrv8gdq9heg0crjw5ujvn75qzhnq5933jdpckaqnj6ndk593pzng47kjsqwwyrku64xr2fsnfymfuxzqq6tyvs95lzxxhunhj636yzjrsp032agln3mgg4przdzhfyquqwj5qfgll398mpnxakpztcv3t0272psh42ezfcvgq4f55xgvvsnupfqgxc7umuf607aj6zcevwyy2hk9r33slrzy38f4rl6kyufn2z60vnqr9pgjn77g4wp9rx6gq5qhsu8zc56dmup8qjpc0w3qqz9aj6urr7dln4sj2ugrtmzr8g6xen9s8pt4c0t84t2pe0fyese87w55ykyhjpqc0ulcvadnk9jvg5ly4ynnksa429xked9ptqh6nf7d7npt6qyrgqqdfkuyws3xuxwkpwtqkf6feakt37r4z63su6qgrk6qave34399xntltjtwyu4jg5fhn5k9mtns26hggpl63qt4tqfr4h7tv2p68hkuvgkpvcg3auew9mvnt6y3h9rhcx6azs5v79p6tnj0nlsrygqw39758k22vzth9wlalhwfwrwxq9efq5vhwmvx50xxlh48x73pmaepy3mv5ljwncrx5w6hn4ft68a0runsws5nwyy800de")

echo "Generating .sops.yaml..."

keys="keys:"
creation_rules="creation_rules:"

for host in "${!user_keys[@]}"; do
  keys+=$'\n'"  - &$host ${user_keys[$host]}"
done

addresses=$(tofu -chdir=opentofu output -json nixos_addresses)
hosts=$(printf '%s\n' "$addresses" | jq -er 'to_entries[] | "\(.key)\t\(.value)"')

while IFS=$'\t' read -r host ip; do
  host_key=$(ssh -n -o StrictHostKeyChecking=accept-new "tinbolw@$ip" "cat /etc/ssh/ssh_host_ed25519_key.pub")
  age=$(printf '%s\n' "$host_key" | ssh-to-age)
  keys+=$'\n'"  - &$host $age"

  creation_rules+=$'\n'"  - path_regex: ^nixos/hosts/$host/secrets\.yaml$"
  creation_rules+=$'\n'"    key_groups:"
  creation_rules+=$'\n'"      - age:"
  creation_rules+=$'\n'"          - *$host"
  for host in "${!user_keys[@]}"; do
    creation_rules+=$'\n'"          - *${host}"
  done
done <<< "$hosts"

result=""
result+="$keys"
result+=$'\n'"$creation_rules"

printf '%s\n' "$result" > .sops.yaml
