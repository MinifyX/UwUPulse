#!/usr/bin/env node
// The App Store provisioning profiles testflight.sh signs with (SIGNING=manual), one for the
// iPhone app and one for the watch app, named "UwUPulse AppStore <bundle ID> (API)".
//
//   ASC_KEY_ID=… ASC_ISSUER_ID=… ASC_KEY_PATH=… node apple/scripts/asc-profiles.mjs <certificate.pem> <folder>
//
// A profile that is valid and names the certificate is taken as it is; otherwise it is made anew,
// so a renewed certificate needs nobody to open the developer portal. The bundle IDs must exist
// (they do since 1.0.0). Prints neither the key nor a profile.
import { X509Certificate, createPrivateKey, sign } from "node:crypto";
import { mkdirSync, readFileSync, writeFileSync } from "node:fs";
import { join } from "node:path";

const API = "https://api.appstoreconnect.apple.com";
const BUNDLES = ["app.uwupulse.ios", "app.uwupulse.ios.watchkitapp"];

function fail(message) {
  console.error(`::error::${message}`);
  process.exit(1);
}

const [pem, folder] = process.argv.slice(2);
const { ASC_KEY_ID: kid, ASC_ISSUER_ID: iss, ASC_KEY_PATH: keyPath } = process.env;
if (!pem || !folder) fail("Usage: asc-profiles.mjs <certificate.pem> <folder>");
if (!kid || !iss || !keyPath) fail("ASC_KEY_ID, ASC_ISSUER_ID and ASC_KEY_PATH have to be set.");

const encode = (value) => Buffer.from(JSON.stringify(value)).toString("base64url");
const now = Math.floor(Date.now() / 1000);
const claims = { iss, iat: now, exp: now + 15 * 60, aud: "appstoreconnect-v1" };
const unsigned = `${encode({ alg: "ES256", kid, typ: "JWT" })}.${encode(claims)}`;
const signature = sign("sha256", Buffer.from(unsigned), {
  key: createPrivateKey(readFileSync(keyPath)),
  dsaEncoding: "ieee-p1363",
});
const bearer = `${unsigned}.${signature.toString("base64url")}`;

async function api(method, path, body) {
  const response = await fetch(API + path, {
    method,
    headers: { Authorization: `Bearer ${bearer}`, "Content-Type": "application/json" },
    body: body && JSON.stringify(body),
  });
  const text = await response.text();
  if (!response.ok) fail(`${method} ${path.split("?")[0]}: ${response.status} ${text.slice(0, 500)}`);
  return text ? JSON.parse(text) : null;
}
const query = (params) => new URLSearchParams(params).toString();

// By serial number: the team may have more than one distribution certificate.
const serial = new X509Certificate(readFileSync(pem)).serialNumber.toUpperCase();
const { data: certificates } = await api("GET", `/v1/certificates?${query({ "filter[serialNumber]": serial })}`);
const certificate = certificates[0] ?? fail("The certificate doesn't belong to this team.");

mkdirSync(folder, { recursive: true });
for (const identifier of BUNDLES) {
  // The filters match parts of names too, hence the exact comparisons.
  const bundles = await api("GET", `/v1/bundleIds?${query({ "filter[identifier]": identifier, limit: "200" })}`);
  const bundle =
    bundles.data.find((b) => b.attributes.identifier === identifier) ?? fail(`Bundle ID ${identifier} is not registered.`);
  const name = `UwUPulse AppStore ${identifier} (API)`;
  const found = await api("GET", `/v1/profiles?${query({ "filter[name]": name, include: "certificates", limit: "50" })}`);
  const same = found.data.filter((p) => p.attributes.name === name);
  let profile = same.find(
    (p) =>
      p.attributes.profileState === "ACTIVE" &&
      p.attributes.profileType === "IOS_APP_STORE" &&
      p.relationships.certificates.data.some((c) => c.id === certificate.id),
  );
  if (!profile) {
    for (const stale of same) await api("DELETE", `/v1/profiles/${stale.id}`);
    ({ data: profile } = await api("POST", "/v1/profiles", {
      data: {
        type: "profiles",
        attributes: { name, profileType: "IOS_APP_STORE" },
        relationships: {
          bundleId: { data: { type: "bundleIds", id: bundle.id } },
          certificates: { data: [{ type: "certificates", id: certificate.id }] },
        },
      },
    }));
  }
  const file = join(folder, `${profile.attributes.uuid}.mobileprovision`);
  writeFileSync(file, Buffer.from(profile.attributes.profileContent, "base64"));
  console.log(`${identifier}: valid until ${profile.attributes.expirationDate}`);
}
