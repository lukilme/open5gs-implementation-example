// Test subscribers: IMSI 999700000000001–05, with the same K/OPc 
// (matching the configuration in ueransim/ue.yaml)

// K (128 bits / 32 hexadecimal characters): The root secret key stored on 
// the user's SIM card and in the operator's database.
const K   = "465B5CE8B199B49FAA5F0A2EE238A6BC";

// OPc (128 bits / 32 hexadecimal characters): An operator-derived key 
// used in the 5G-AKA (Milenage) mutual authentication algorithm.
const OPC = "E8ED289DEBA952E4283B54E88E6183CA";

// Generates IMSIs from 999700000000001 to 999700000000005 (15 digits). 
// The structure follows the international 3GPP standard:
const d = db.getSiblingDB("open5gs");
const ambr = { downlink: { value: NumberInt(1), unit: NumberInt(3) },
               uplink:   { value: NumberInt(1), unit: NumberInt(3) } };
for (let i = 1; i <= 5; i++) {
  const imsi = "99970" + String(i).padStart(10, "0");
  const doc = {
    security: { k: K, amf: "8000", op: null, opc: OPC, sqn: NumberLong(0) },
    ambr: ambr,
    slice: [{
      sst: NumberInt(1), default_indicator: true,
      session: [{
        name: "internet", type: NumberInt(1),
        qos: { index: NumberInt(9),
               arp: { priority_level: NumberInt(8),
                      pre_emption_capability: NumberInt(1),
                      pre_emption_vulnerability: NumberInt(1) } },
        ambr: ambr
      }]
    }],
    access_restriction_data: NumberInt(32),
    subscriber_status: NumberInt(0),
    operator_determined_barring: NumberInt(0),
    network_access_mode: NumberInt(0),
    subscribed_rau_tau_timer: NumberInt(12),
    __v: NumberInt(0)
  };
  const r = d.subscribers.updateOne({ imsi: imsi }, { $setOnInsert: doc }, { upsert: true });
  print("assinante " + imsi + (r.upsertedCount ? " criado" : " já existia"));
}
