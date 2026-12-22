#!/bin/zsh
# Lädt alle Bilder einmalig von Wix herunter und speichert sie als optimierte WebP-Dateien.
# Aufruf: zsh tools/bilder-laden.sh   (aus dem Projektordner)
set -e
cd "${0:A:h}/.."
mkdir -p assets/img/gross assets/img/klein

BASE="https://static.wixstatic.com/media"

# name|wix-datei
BILDER=(
  "haus|f4b234_889b022172854ef2b4788763c84d0749~mv2.jpg"
  "dach|f4b234_b8f1dc1ffc134554b5a37ad6dc102dd9~mv2.jpg"
  "deich|f4b234_700609aacd4a46a88076c33615f648f5~mv2.jpg"
  "hund|f4b234_9f90cd7b452b42e884fdd3386953edbe~mv2.jpeg"
  "strandkoerbe-mond|f4b234_d105959b92324bae9f976c3eb827e705~mv2.jpg"
  "watt-abendrot|f4b234_28f4c6e1156a4c47a63db5f5ba18e64e~mv2.jpg"
  "watt-sonnenuntergang|f4b234_f8c9b269720942f49c6f182141c2085d~mv2.jpg"
  "karte-region|f4b234_698a476c6bc048ebafd02d98ad8c10c8~mv2.jpg"
  "karte-langwarden|f4b234_f6ef410f18194c648dbb1dcc416b9862~mv2.jpg"
  "karte-burhave|f4b234_bb7ecd061a3547c9917fed327744aa92~mv2.jpg"
  "kueche-detail|f4b234_260536d527174ff5b76d4e2a7ee15eed~mv2.jpg"
  "spielscheune|f4b234_7e00a341ddd64844a7efdd00c61cfe5f~mv2.jpg"
  "cocktails|f4b234_eb857102c99f4d9eb05ad273cd250e99~mv2.jpg"
  "mojito|f4b234_e3ed0b2b5769464683228e0eb5fc3e17~mv2.jpg"
  "watt-abend|f4b234_a1ddec0db9654493b21b41beb04d993a~mv2.jpg"
  "lagune|f4b234_b43125f02e2244779f5d0159f1553a78~mv2.jpg"
  "fernseher|f4b234_e73ca1d7a3414b20be36e4432c63d06d~mv2.jpg"
  "ausflug|f4b234_4273a7a1de854dc8b0dcd5eb6f7ccc33~mv2.jpg"
  "salzwiese|f4b234_935ca199f54548dcb9ccf1e5ce17bee8~mv2.jpg"
  "strandkiosk|f4b234_d3f37c036e7a4e6d9e43365ef6a56326~mv2.jpg"
  "infrarotheizung|f4b234_a53fc1a6ea914e97ba00dd26d3da4066~mv2.jpg"
  "deckenlampe|f4b234_32a024b0dd8146ebb4c7b6a77be78d53~mv2.jpg"
  "garten|f4b234_fe943e60e65a44cf828101d0133265b2~mv2.png"
  "wohnung-01|f4b234_3f7bc9de4b524d348ea1d41ac1257bc0~mv2.jpg"
  "wohnung-02|f4b234_4a1268cafe3c4749af72f86b1c8da1ff~mv2.jpg"
  "wohnung-03|f4b234_508d3559990f49f6806efe67532e1149~mv2.jpg"
  "wohnung-04|f4b234_388a7ddc57544b299eb86956ff640fde~mv2.jpg"
  "wohnung-05|f4b234_ae29fe8e75ff45f3af6bded3d5190349~mv2.jpg"
  "wohnung-06|f4b234_5d80e41167934893a15254c6f8d1422b~mv2.jpg"
  "wohnung-07|f4b234_6d69fd8d33cc4efca9edac4464be1678~mv2.jpg"
  "wohnung-08|f4b234_af6e0ec8ae804ec9aac0f74f78a86b9e~mv2.jpg"
  "wohnung-09|f4b234_fb56d20a75364c4db3df3686d77ad280~mv2.jpg"
  "wohnung-10|f4b234_3e9929b49d9b43c393d6d1fca50624a8~mv2.jpg"
  "wohnung-11|f4b234_85210ff405b24beabe12825f8e8b3788~mv2.jpg"
  "wohnung-12|f4b234_209d24b55607467fa2fa70f1aa93276d~mv2.jpg"
  "wohnung-13|f4b234_cec34afaff5c4170843f6d2aa813ae6d~mv2.jpg"
  "wohnung-14|f4b234_f6aab31fbd69481688db9a7e7d588ba7~mv2.jpg"
  "umgebung-01|f4b234_49ed5b0fc65f4f5ebb1694b3bf7b2a55~mv2.jpg"
  "umgebung-02|f4b234_0d47063aff1446718312092258d4e725~mv2.jpg"
  "umgebung-03|f4b234_35819f9fc6a842df917388daec6d54ec~mv2.jpg"
  "umgebung-04|f4b234_8db4e8a26da14aef933834aa67c32702~mv2.jpg"
  "umgebung-05|f4b234_6794cbf7740341aca00911241d40120a~mv2.jpg"
  "umgebung-06|f4b234_8bdb955850ea447d9292cc655772e5e0~mv2.jpg"
  "umgebung-07|f4b234_eda058cd745d4992b56d26aee86ecea1~mv2.jpg"
  "umgebung-08|f4b234_dfbe8a1b527d42a39f15ae2faa1f38dc~mv2.jpg"
  "umgebung-09|f4b234_774fad4f72f843d7a219f2262ed9d252~mv2.jpg"
  "umgebung-10|f4b234_252076823fcf43ea86bf205e7ba0950b~mv2.jpg"
  "umgebung-11|f4b234_ec0ff55c79d4492198a6422123fad99a~mv2.jpg"
  "umgebung-12|f4b234_a3c65b5f0e7e4c5886919df6d8b4c7f6~mv2.jpg"
  "umgebung-13|f4b234_59cbf96fb74143c3aa1c118bf4a0ee6c~mv2.jpg"
  "umgebung-14|f4b234_e6ecc4c5566446f3af53eff47208761a~mv2.jpg"
  "wohnung-15|f4b234_920e97089c394879b6bdf4fe84613509~mv2.jpg"
  "wohnung-16|f4b234_ac5d0f320528481596549359f0987f33~mv2.jpg"
  "wohnung-17|f4b234_36307678f06d4f37bf83eb43e2c7ba57~mv2.png"
  "wohnung-18|f4b234_c5a95a34eb3f462f91926f1576b573c7~mv2.jpg"
  "wohnung-19|f4b234_e669d277404d4b97b78fbf386fee5f55~mv2.jpg"
  "wohnung-20|f4b234_841e397fda184a509b5b8a97c7854ef6~mv2.jpg"
  "wohnung-21|f4b234_c7173615e74f45c9bcaa6e754787d98b~mv2.jpg"
)

for eintrag in $BILDER; do
  name=${eintrag%%|*}
  datei=${eintrag#*|}
  # Große Version (max. 1920 px) und Vorschau (max. 720 px), von Wix serverseitig als WebP gerechnet
  curl -sSf -o "assets/img/gross/$name.webp" "$BASE/$datei/v1/fit/w_1920,h_1920,q_80/$name.webp"
  curl -sSf -o "assets/img/klein/$name.webp" "$BASE/$datei/v1/fit/w_720,h_720,q_75/$name.webp"
  echo "ok  $name"
done
echo "Fertig."
