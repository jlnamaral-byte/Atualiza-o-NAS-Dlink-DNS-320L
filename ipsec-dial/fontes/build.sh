set -e
P=/tmp/src/arm; T=/tmp/src/tc
export CC=$T/arm-cc AR=$T/arm-ar RANLIB=$T/arm-ranlib STRIP=true CC_FOR_BUILD=gcc
cd /tmp/src/gm; ./configure --host=armv5te-unknown-linux-gnueabi --prefix=$P --disable-shared --enable-static CFLAGS="-O2" >c.log 2>&1
make -j4 >m.log 2>&1 || { tail -5 m.log; }
make install >>m.log 2>&1 || tail -5 m.log; ls -l $P/lib
cd /tmp/src/ss
./configure --host=arm-linux-gnueabi --prefix=/opt/ipsecdial --sysconfdir=/etc/ipsec-dial --with-piddir=/tmp/ipsec-dial --with-swanctldir=/tmp/ipsec-dial/swanctl \
 --disable-shared --enable-static --enable-monolithic --disable-defaults --enable-charon --enable-ikev1 --enable-ikev2 --enable-swanctl --enable-vici --enable-gmp --enable-aes --enable-des --enable-md5 --enable-sha1 --enable-sha2 --enable-hmac --enable-kdf --enable-nonce --enable-random --enable-socket-default --enable-kernel-netlink --enable-libipsec --enable-kernel-libipsec --enable-xauth-generic --enable-cbc --enable-pem --enable-pkcs1 \
 CFLAGS="-O2 -I$P/include -Wno-error" LDFLAGS="-L$P/lib" >c.log 2>&1 || { tail -20 c.log; exit 1; }
make -j4 LDFLAGS="-L$P/lib -all-static" >m.log 2>&1 || { grep -nE 'error|undefined' m.log | head -20; tail -5 m.log; exit 1; }
file src/charon/charon src/swanctl/swanctl
