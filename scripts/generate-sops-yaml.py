from collections.abc import Iterable
from pathlib import Path

from utils import get_tofu_applied_addresses, run

TRUSTED_AGE_KEYS = {
    "theearthVscode": "age1pq1qgcnujvr02jgz9jdzcj2x2qaqjvhd8g4tqu7jwyuq42nnnpe4js42f7fgn8cpgxxv9xcqx6w9dmcqtrjjgcf4y7ya89hgeed3qqf3ah9fr2u9su9xsa487pwx22n2zn5hjhqs2sc5yj33yexngqu750cnpkvyfdflg97lgw27wt299ehhy0w2qw36dgcw6mqyhrh9enjxar440f4wshv0d2dtnpgld36dk48jt8pq9jp069vzsrsxyet3usk5p606aj032mrwwnre02yq585pxjl0wwl2gm7t5zz6fdv8mnr00lyqp3dgva097q9e854syd9sevynpe493gwfvsgg0gh84hjwt6yvx23mwq8lmszmqvgxh9wcxncapkkvynr6ks83rcrylmwzfxw8ynpzyejtje9p59z4epjexpguvskr4z8xwk2s7dp5g0avrhqxsf0wpw0ska5tpaup7wkpjy8kvgvcgc9aww9h7gvyr69wwggv88azdsgans3fyfg3wn40sg7ctzx6gaulk4929zz5gz72jfjv7pwadvhctu6pwntjp2vsenngepukut399dpg8u3gvltj4r9kyv50dygccwywx3cnfjejempavlcm7tzp0zfvsgsfx393vk8vrrr5npwtr6xvt99sjt7rw3emfq5r6kr2cgt2qj3h8jy8vs843qe8zgstcgrjkqm2w7lkt4n38r73957fyr26mjt8vcyc4qfzgw2ugcv67epww2c0p3wv4cmp2jmaa5uka6xveq4457we3jn632yaqntkgf84kspqyxa5v8hnqnhgucn2lj9dv9z334aewlhuj6zw9ea7yt9jasjhaups6r7nxk7fp9ksyg4syng4g24pvd2txm0mujgamnm4mt2fnulejpv9s34sxndpkwypvjksytpstuhw7kyy69qrwqvcgxt5n0fxj56hpzz0ejx8erm3anchr0lhprxyca7wkvt0p4z7xjgh5j989atk67sqpyzvj56ex0489hytr9ejv4nxs5hhdr8qsejtjrunwg0upgwdqq5ghfq0rufy88yt8zts8y0lst78nxx4c6k8mcjf9gahgp4s9sf50gzejyj4j7ww2kj8zhvk9rpl86f7wr4yrzyjken7jfgl23yd2g8pgup0cu9ycxd3f8kz3s8pdxzt8xqddvvpqf8k64ntzamzj38g4zkdf65r20xmqx20qdscyjfynpqqytsvwqhpsskt5ktj8shvsnmr6zvcrukspu4rs50gx48nd39neaqcymcnqu6samrjdfejlm3q9n742867zc74xzekxcz2gatgd0rvg2k42j8h6clwjcxmqph4emcd9wf0vpyxe9waw9ye2luf4ue5gnjfflpd76sxj6y709p52532cxyu0ylkfdx6h29fdx8efguvpxh0yf9vgga2mq3wd8683649ppnuvremq5hwvevzvt3njyrc76lwkla9ppx8luztwr64xn55x6tm94rtj3n4y22e3l8ga8v9ng78t9q0v9w56zse764skdl22xrykl7mqacgjsgrdegn250csj0um9s8u58fq353rf5yzgm4q83q6gjrja3lnef22a530myvaxgk67j8k6vq8nhvxa5yqyurg6ukxmakxq7kysr36gg9c8lkvlfc2qkzc2nrws8l5595nfhpgvj2yau8k3mla9nmzahqe6jp335kq38uxghtve26t7hca9023fh9dxttakqn2z4asktvgs05fp754pfkwxqa0aptc4f3knk28p52cj4zjmdvv52sfhqspkhhxzz6g4pmw3n3jj4fs665ekfy3aa098x23uvfnxcaqvwrkpdx0m8n5un658ryndcackqmmrj0ck8ml070gfxllyv75vj9p0zqnapc0xk9dqetdqugkl9en20tq2sveda9njg9u7m8hwy",
    "theearth": "age1pq1vs3t52hnq573jtgnar8z0vgk6ha5p57tnfjwdy96x6pj8xyt0appfpph4df4x30h6x9h2qaum64zz6mc537hsy8u8wac67jd73m2lmfrskch22f3kv0cr9s4yfjx6qcpjkll5qmz670pqcg8jrzg9acnnfnerppcq72jw3emh5psc3gyrn94wvn9z7cl99ejqvjp4gv6pfjvtfx7rp8w65n9xxdnt08k0gtv5al5hzps62su8d4rcd88p25ztn37ss2mmsy5q4mxf3nvtat95nqq03p4jcez0rsrnuwkhdmm2sz9wc0lxhrql6em3ezpzdypgjn2qucm6f9pg4wzp9eesqxp387f98zmjkru2lryxpjh00y0vg6f9wzek92und969rcm9ccqgdnrlp5qa7aqdmpnz2n8jl39v9vh7auc6s67vqxzca9z3nt2wy7g7jp5z2d46hrxrlqkth00rv3ncjflf63ws4zyzj5p0nhu5m0l7gpjpsj5nkcpqhncqlaavzqxu5kzff2ycvtpv64m0ktw2t6wdgj5j5r3qypp3hsknfgkhq4m5krsrs6a9pgtl2y4d46gefjmj2arkqv4j47zc08u2zk793hn8fxtfknvg6eg9d9gn6q0rjlvlwkzxx9duxq33rgjg6mccgvrss8yp7wgprjnlprceuqawr3ypqu44se455vnq0esxdv6zc7l323632c6v423yfqmthqags0c6cn34uzhsztkxf8nwnud4grs6daa8yxq8wjqsmupyvwhk3aqgsretwrwnjcql5cn44rk2g4dxg85fc5nlejhf2exqd2mqc883t8ysgvkj2vguhj2ts6653q4l90yzdf5z3kgfutvkgrmcz3cy2uxaq6jckaj0gcf5um633etrjhfl2fjcw7yj03jv37qe9h3v7vyngrv446czg0gcv49wc54adpvkwvzzzmrx5df32ergu0puawwxu26crxv4993rh8lcqad5zktd52wkt2njwfhjc3w4jlf2znue2vzfvez3leqsvav4p8tc45kkccln4e2d2jtz6wa5hqpx3c58ugwp3uvaem530uhx5a2jp7zpu6z63x9s3tvjehhpy4crpzgpxe74q9pe5qqj63xqqarsvd3u3dgmqjh9rgkfdknhffn2j080w4xj5yepa0ffhm7wgjgzkszmfzt9djuvpy3rvh28gqt75tc7266am5rpnaph236dz33s7z9qty3zuquyx6n0e8s4qm8gcxrdpg0q24290wmny49jpgv2smz8rr7wa95f8v8pg0ryj6awk92h7vmjrv8gdq9heg0crjw5ujvn75qzhnq5933jdpckaqnj6ndk593pzng47kjsqwwyrku64xr2fsnfymfuxzqq6tyvs95lzxxhunhj636yzjrsp032agln3mgg4przdzhfyquqwj5qfgll398mpnxakpztcv3t0272psh42ezfcvgq4f55xgvvsnupfqgxc7umuf607aj6zcevwyy2hk9r33slrzy38f4rl6kyufn2z60vnqr9pgjn77g4wp9rx6gq5qhsu8zc56dmup8qjpc0w3qqz9aj6urr7dln4sj2ugrtmzr8g6xen9s8pt4c0t84t2pe0fyese87w55ykyhjpqc0ulcvadnk9jvg5ly4ynnksa429xked9ptqh6nf7d7npt6qyrgqqdfkuyws3xuxwkpwtqkf6feakt37r4z63su6qgrk6qave34399xntltjtwyu4jg5fhn5k9mtns26hggpl63qt4tqfr4h7tv2p68hkuvgkpvcg3auew9mvnt6y3h9rhcx6azs5v79p6tnj0nlsrygqw39758k22vzth9wlalhwfwrwxq9efq5vhwmvx50xxlh48x73pmaepy3mv5ljwncrx5w6hn4ft68a0runsws5nwyy800de",
    "finux": "age1pq1lvfhg375w02yw2cxtt9axr9heugtv4nv9szygdzzzqufl4dpzvrjvpz4r85hgpnuvp7f8xe52vr8djq9rud7vflsv7eua7ypm4jm0yesetz3sl0e5x2jtgswgxd94f8p0d2nvne03z703dusayfjaly3g4fjqfupuapwep3qkxmr4thxjtfckj4gnd64dsg72lry3rmxvdqx8pslcp2zlyuxghaxvy22sgsj22j9ldtwh3cfzsrxalcvywczj05v6eyen6c7qhdj4dpmdsqnhxug2djfmqtua4vsjpt54z6f2j4lavcc0xamcmpq72djc4kuwnulkchl092gzum5cygrjldsq0f86v9x0xnu9ldfnfm453ggxf3vl2mz3aq3x6d6pu3xgjtrdsvvyq6w77dnjefx8l6rrlam58haqcvxlq3433ez59er4fynfxp5jt9yvggeau62zecntjfv0ws67ppwzpqgt9dta838s74cefv9vdkeplzdxmjfevv2d8982zz5ap2yd73eey255yprvun453geufxtjs34r9ne78epd2gwqy9efj0zkpfr2au5annsxy80pxe3jkdsxcafd7c9f265xksj2mahgsp0el9scqtem5tj5xsp5q4zw2mh0zy85uscreu2kxq72dunwurvycwgptqm2mly38d3tdc96jtggh995pjxla2upu9dfz0c2x5te3t27xnmefc6s6z6qe20cq96hkpg6pce28f4say8vn8jyzxjtzny4lp96vfkf830n8g0qpyh52rssl4yhm0nhhfzx9jn09jsw2ejcl39ndwvyf7fs2t2ewpqplp3wtgf38vhx8h7rzhcs7qy5qj3w2snzrdmde6k8fk4zsv3y4rs42t842j48fyjefe8vaw8r6uclmz59vd5t0ulg6wvx23k632e686873t9ddd0fjnkm9vcfata6wtcky8ckj9fh82hkskmfm9zdvgxrpj6xhd5s0699vudn94v7n96dn0rslnlhzvjggqu7xpl6zvs088rc7suhjyj9y33x2a42qn9dyktjdgxv433y9qppw6j666ftvupwc9gjv8vwj46rxsetas2rhk5n70np0hl3vxwwuaeelkygczty5tv88kqmgn542nddu9tng7yklc64sn7r2qgptpj25xgyydjeug5qwdjdzuq72twdujgfndqfefm5g8xp9fdf4rsaazycnke3wsmj54wgelzac790n597j4c5cy8fs5e02cz634zrhsclu493qe8kuw8e3xctvg8m0ahakatcyp4jvdu3yqdeqf0g0vqusjxpl3vxl7pnyp4mfpre89ysjs2vfuq5ff7mg4q3puvtngfrjhs8nypddlgsxkvm92fnjvc3pmzs32h580jd34a8tzsufqqhv9vhxwdey5j4djp6wds6hu25dtnyqtuqdmxlw3wvxcn734vtg7xefglxfc5k575wu46a43fj6lrhljyw6h6uvknq0z8h6cs5mt5r5nhcq2g6kg5eq4ddcrg42rhx3lztwls43venudc4smptggckdl3sr0q7zrpe97f463444rp0xs8s59a549m3eutn2kqpzkckc84q2pmgg2tksfdxpw2jntgf7u2j79v76mf6w96ey98hwakngua3fnq43hntut8g06cr769989twnqjewnl5cgqcrycmlrfqg0gfrdrug6mla78n0s4nj29gwtkse596stshu57l5ftz5yc2lflnsdazsu4wg6mrp567za9sphwzprndznkf392jzn2seqq5ykeq2lj6zjlgj7qvsykxzhqp6dr28rafwakvpqrahkzxvxjvc3un5zhr8fnls4x4ggjv65p2zgzlk3ev567dyl33px6gujcge2qfpe5e088v8ggy5szacpfj4fcxv8l7as2nrfmfyljjx48",
    "finuxVscode": "age1pq13zd5fvncx56zrd808xaghqpxtur3z502n9krd80gl2k9rga60rczzng4ku99xma0es3a3720yjm5nn3zev2x89jpfgh89gg5dnj57lnmjmaa0qsfdj0n9nytkfmcmkquhehuv59rc5r03qr3683324uydkzwvqqjdwzypxvazgyeu9zfvcjq3f7vrwu96srkw7fj4kctqm7ac65ekmrk3c3g9qrzhxl9w75m386errqsjpuf87rvc7p5n0ayq36ssj0rl69m6vszd9qvx6c3rjeky5ewpc6z7kjyvzjh5ux45kdkqjdy2s9x8lwx8g6yx5085e8fqaxyyqydr73cnt9hd436ytn3xuwjrlzw5v5npttc2gfwxrgzmptehxvzs2tya4gm97uwp3qv83ty7p6ch3xfz5hsgmedjnlgs9fne2ch2vpch7jxx6ww4z2g6hy65caakw5f70z48uq4pjk5uedn4qrygr2cvqwhjwf9gx5da9rj3v6ednsqf7f5q386e24rgppa3pqd2sn4srkzelh549c8uplp5k5gcp49cpyzvcv6yzlh6df5jeflmk9uqr0mjgal3ykquvcfwaspxj6mw29ndpyzzmw3ucnvny9fuxgguc0n4r2342p3ps5udc96ufm4znqvyx8pxsf5jp6yvafvfs6ywv8ze5zg4rwtc8pqz4j68qyn3vgcvpkkseqsl3kamycygyffmq3fvq42d2rly9jhp7kpuhx8q85xzpq3cgrswg7gz4t3rzvsh08zefjsn9qj3qluaj9ul5qv7eu20y8k03zsqw35l42dhmgz6m94p4z3hwyzw5xe4kn9gnara03u4arz93445ezrh7c36w5ycfnf8js35cd7yjlvwz3f8l68n2ve43nc3rxmckxau7ta3t66g2yrktr74fm9vcu2wx2cu75vnrcvdxqdz47fuec3h3s0pqvcmk943cm25709eq3s2drhw3aeakncfpm2qda9vqlpp2u290a2ruamt9zlkqazv895tmppq6scks4jzfjmq2ccmwd95puqctdcuute4mz4p0s5v708skawhrqvj9at02kpy5pgc75jfcm049t8kfjgcgxffrsray0k5pt7zhzsmptf40zf8zhxydzzwf7pyqtxzjf8zzp6hrgvtyxgqypduqstt4jhka0hxff8zxx00spkzsju8ctjp7y2ezj7gzs78jkynnc88p3vgyxuey8vdse2pxy8wxgxawketsj34v6s88zw55y93unrrxqqj7gsp2hu5fludeu8trwrt22g8h38xut7kuqyhywg7hdjfjc68yxq4xt39p6euypsf4fytav83yh2j4z95yxu8dzflsx97xqmt4ugwusc42lj7dvdzgyvm05z8mzvrsme2uytevcql0vp0rsychkwwc55va8jyzauzpp80enycsewtsmv2uph49pwayffltrjg2wfr2vlvxc88jvkcx79wug837xu332k24nlr2e64068lmgexud2fplwk29pg7gp3xgjyac6jdvywhjw6wuepxj2ycnspaeg3dum2jpn5cwnygzq63q5nf958w3hy469a2eacmz662ncf823vztaklz7hffk4puxm2tmnyxccaecyag9dd720mrgz67t7pwj22twrp7zqupvrxch7nnxs6rkcemeydhw0npetvjvl3ug8ez8rm8s532h4vf4mwjrjrceudsqds6ekzpehz4hrazs8qjq9jsmgrgyrnhr799jq9cn255uurqpg8cecghlwc9a5f44ynwgz5er0qhk27lgh2vzsagzrhvhfydhwumct9ryh96na5f8hk0kc0lq379nutk4s674knpnx0adm65drm70ttqavtl9q0daa2tsjtcf066qfks5yegy8ysdn07f40pc2k9q6l4auapv408s9uyv2vuy",
}


def get_vm_age_keys(addresses: dict[str, str]) -> str:
    r"""
    Returns a string containing all VM `age` keys, in the following format:

      - &hostname1 age1...
      - &hostname2 age1...
      ...
    """
    keys = []
    for host, ip in addresses.items():
        host_key = run(
            "ssh",
            "-n",
            "-o",
            "StrictHostKeyChecking=accept-new",
            f"tinbolw@{ip}",
            "cat /etc/ssh/ssh_host_ed25519_key.pub",
        )
        age_key = run("ssh-to-age", stdin=host_key.rstrip("\n") + "\n").strip()
        keys.append(f"  - &{host} {age_key}")
    return "\n".join(keys)


def generate_sops_keys(addresses: dict[str, str]) -> str:
    r"""
    Returns a string containing all trusted and VM `age` keys, in the following format:

    keys:
      - &trusted_hostname1 age1...
      - &trusted_hostname2 age1...
      ...
      - &vm_hostname1 age1...
      - &vm_hostname2 age1...
      ...
    """
    keys = ["keys:"]
    for name, key in TRUSTED_AGE_KEYS.items():
        keys.append(f"  - &{name} {key}")
    trusted_key_string = "\n".join(keys)
    vms_key_string = get_vm_age_keys(addresses)
    return trusted_key_string + "\n" + vms_key_string


def generate_sops_creation_rules(addresses: dict[str, str]) -> str:
    r"""
    Returns a string containing all creation rules, in the following format:

    creation_rules:
      - path_regex: ^test/secrets\.yaml$
        key_groups:
          - age:
              - *test1
              - *test2
      - path_regex: ^test3/secrets\.yaml$
        key_groups:
          - age:
              - *test4
              - *test5
    """
    creation_rules = ["creation_rules:"]
    opentofu_creation_rule = generate_one_sops_creation_rule(
        "opentofu", TRUSTED_AGE_KEYS
    )
    creation_rules.append(opentofu_creation_rule)

    for host in addresses:
        creation_rules.append(
            generate_one_sops_creation_rule(
                f"nixos/hosts/{host}", [host, *TRUSTED_AGE_KEYS]
            )
        )
    return "\n".join(creation_rules)


def generate_one_sops_creation_rule(
    directory: str, recipients: Iterable[str]
) -> str:
    r"""
    Returns a string containing an individual creation rule, in the following format:

    - path_regex: ^test/secrets\.yaml$
      key_groups:
        - age:
            - *test1
            - *test2
    """
    creation_rule = []
    creation_rule.append(rf"  - path_regex: ^{directory}/secrets\.yaml$")
    creation_rule.append("    key_groups:")
    creation_rule.append("      - age:")
    for name in recipients:
        creation_rule.append(f"          - *{name}")
    return "\n".join(creation_rule)


def main() -> None:
    print("Generating .sops.yaml...", flush=True)
    addresses = get_tofu_applied_addresses()
    if not addresses:
        raise SystemExit("No applied OpenTofu addresses")

    keys = generate_sops_keys(addresses)
    creation_rules = generate_sops_creation_rules(addresses)
    Path(".sops.yaml").write_text(keys + "\n" + creation_rules + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()
