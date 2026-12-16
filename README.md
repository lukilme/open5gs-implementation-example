```markdown
# Open5GS 5G SA in Docker (Arch and Ubuntu)

Everything runs in containers: **MongoDB + Open5GS 5GC (NRF, UDR, UDM, AUSF, PCF, NSSF, BSF, AMF, SMF, UPF) + UERANSIM (simulated gNB and UE)**.
On the host you only need **Docker + Compose v2** and the **sctp** and **tun** kernel modules. No Open5GS dependencies are installed on the host.

## 1. Host prerequisites

**Ubuntu**
```bash
# Official Docker: https://docs.docker.com/engine/install/ubuntu/  (includes docker-compose-plugin)
sudo apt install linux-modules-extra-$(uname -r)   # only if modprobe sctp fails
```
**Arch**
```bash
sudo pacman -S docker docker-compose docker-buildx
sudo systemctl enable --now docker
```
Both: `sudo usermod -aG docker $USER` (log out and back in) and then:
```bash
./scripts/host-setup.sh      # checks docker, loads sctp/tun (persistently) and checks for subnet conflicts
```

## 2. Starting up

```bash
docker compose up -d --build     # 1st build takes a few minutes (downloads the Open5GS PPA and compiles UERANSIM)
./scripts/test.sh                # end-to-end test (ping + HTTP going out through the 5G tunnel)
```
With WebUI (http://localhost:9999, login `admin` / `1423`):
```bash
docker compose --profile webui up -d --build
```

## 3. Daily usage

```bash
docker compose logs -f amf smf upf          # follow the core
docker compose logs -f gnb ue               # radio side
docker compose exec ue ping -I uesimtun0 -c 3 8.8.8.8
docker compose exec ue curl --interface uesimtun0 https://ifconfig.me
docker compose exec ue ./nr-cli --dump      # lists UEs
docker compose exec upf tcpdump -ni ogstun  # user traffic
docker compose exec amf tcpdump -ni eth0 -w - sctp   # NGAP
docker compose restart ue                   # redo registration
docker compose down                         # stops everything (keeps the database)
docker compose down -v                      # wipes the MongoDB too
```

## 4. Customizations

* **PLMN/TAC/Slice**: edit `config/open5gs/amf.yaml` (guami, tai, plmn_support), `config/ueransim/*.yaml`, and the `nssf` section; then `docker compose up -d --force-recreate`.
* **More subscribers**: via the WebUI or by adjusting the loop in `scripts/seed.js`, then `docker compose up seed`.
* **Real gNB/UE (srsRAN, USRP, etc.)**: publish the AMF's SCTP port on the host (`ports: ["38412:38412/sctp"]` in the `amf` service) and use the host IP as the AMF address; the gNB also needs to reach the UPF (GTP-U, UDP 2152).

## 5. Architecture tests

```bash
make test-host  # Docker, Compose, SCTP/TUN and host network
make test-core  # MongoDB, subscribers, NRF, SBI, SCTP and UPF
make test-e2e   # NG Setup, registration, PDU session, DNS, NAT and Internet
make test       # Runs the entire suite
```

The tests show `PASS` or `FAIL` and display the relevant logs when something fails. If the data plane fails, check NAT on the UPF and the host's firewall/forwarding rules as described in the common problems section.
```