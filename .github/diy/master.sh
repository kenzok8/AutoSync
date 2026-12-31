#!/bin/bash
function git_sparse_clone() {
branch="$1" rurl="$2" localdir="$3" && shift 3
git clone -b $branch --depth 1 --filter=blob:none --sparse $rurl $localdir
cd $localdir
git sparse-checkout init --cone
git sparse-checkout set $@
mv -n $@ ../
cd ..
rm -rf $localdir
}

function mvdir() {
mv -n `find $1/* -maxdepth 0 -type d` ./
rm -rf $1
}
# ── luci-app-lucky 取 gdy666 官方版（作者自维护，与自家定制二进制 matched）；lucky 二进制包从自有 wall 仓库取最新版（#564）──
git clone --depth 1 https://github.com/gdy666/luci-app-lucky lucik && mv -n lucik/luci-app-lucky ./ ; rm -rf lucik
git_sparse_clone main https://github.com/kenzok8/wall wall-lucky lucky
git clone --depth 1 https://github.com/sirpdboy/luci-app-netwizard app-netwizard && mv -n app-netwizard/*netwizard ./; rm -rf app-netwizard
git clone --depth 1 https://github.com/kiddin9/luci-app-dnsfilter
git clone --depth 1 -b openwrt-18.06 https://github.com/tty228/luci-app-wechatpush
#git clone --depth 1 https://github.com/ntlf9t/luci-app-easymesh
#git clone --depth 1 https://github.com/sirpdboy/luci-app-advanced
git clone --depth 1 https://github.com/jerrykuku/luci-theme-argon
git clone --depth 1 https://github.com/jerrykuku/luci-app-argon-config
#git clone --depth 1 https://github.com/QiuSimons/openwrt-mos && mv -n openwrt-mos/*mosdns ./ ; rm -rf openwrt-mos
#git clone --depth 1 https://github.com/sbwml/luci-app-mosdns openwrt-mos && mv -n openwrt-mos/{*mosdns,v2dat} ./; rm -rf openwrt-mos
git clone --depth 1 https://github.com/kenzok78/luci-theme-infinityfreedom ifit && mv -n ifit/luci-theme-ifit ./;rm -rf ifit
git clone --depth 1 https://github.com/sirpdboy/luci-theme-kucat openwrt-kucat && mv -n openwrt-kucat/luci-theme-kucat ./ ; rm -rf openwrt-kucat
#git clone --depth 1 https://github.com/kenzok78/luci-theme-argone
#git clone --depth 1 https://github.com/kenzok78/luci-app-argone-config
git clone --depth 1 https://github.com/kenzok78/luci-app-adguardhome
git clone --depth 1 https://github.com/kenzok78/luci-app-advanced
git clone --depth 1 https://github.com/kenzok78/luci-app-aliddns
git clone --depth 1 https://github.com/kenzok78/luci-app-eqos
git clone --depth 1 https://github.com/kenzok78/luci-app-easymesh
git clone --depth 1 https://github.com/kenzok78/luci-app-fileassistant
git clone --depth 1 https://github.com/kenzok78/luci-app-filebrowser
git clone --depth 1 https://github.com/kenzok78/luci-app-guest-wifi
git clone --depth 1 https://github.com/kenzok78/luci-app-gost
git clone --depth 1 https://github.com/kenzok78/luci-app-smartdns
git clone --depth 1 https://github.com/rchen14b/luci-theme-glass
git clone --depth 1 https://github.com/zzsj0928/luci-theme-liquid
git clone --depth 1 https://github.com/mrjoechen/luci-theme-carbon
# ── carbon 上游仓库含开发期文件：styles/ 是 CSS 源码（编译产物 carbon.css ──
# ── 已提交在 htdocs/）；scripts/tests/preview/package*.json 不参与打包； ──
# ── keys/ 是签名密钥的开发侧副本（运行侧那份在 root/usr/share/carbon/keys/）； ──
# ── docs/ 只留截图。README 两张图原在 .github/screenshots/，.github/ 会被 ──
# ── 文末统一清理，先移到 docs/screenshots/ 并改 README 里的路径 ──
mkdir -p luci-theme-carbon/docs/screenshots
cp luci-theme-carbon/.github/screenshots/*.jpg luci-theme-carbon/docs/screenshots/
sed -i 's|\.github/screenshots/|docs/screenshots/|g' luci-theme-carbon/README.md luci-theme-carbon/README.zh-CN.md
rm -rf luci-theme-carbon/scripts luci-theme-carbon/styles luci-theme-carbon/tests luci-theme-carbon/preview luci-theme-carbon/keys luci-theme-carbon/package.json luci-theme-carbon/package-lock.json luci-theme-carbon/docs/*.md luci-theme-carbon/docs/releases
# ── luci-theme-vantage + luci-app-vantage + 3 个卫星包：同一仓库五个包，只留五个包目录； ──
# ── 另把 README/CHANGELOG/截图留进主题包（README 里的图是相对路径， ──
# ── 只改 logo 与 NOTICE 两处包名前缀；docs/ 其余文档、tests/ 等不带入） ──
git clone --depth 1 https://github.com/anothaDev/luci-theme-vantage vantage
mv -n vantage/luci-theme-vantage vantage/luci-app-vantage vantage/luci-app-vantage-aps vantage/luci-app-vantage-tailscale vantage/luci-app-vantage-traffic ./
cp vantage/README.md vantage/CHANGELOG.md luci-theme-vantage/
mkdir -p luci-theme-vantage/docs/screenshots
cp vantage/docs/screenshots/*.png vantage/docs/screenshots/*.webp luci-theme-vantage/docs/screenshots/
sed -i 's|luci-theme-vantage/htdocs/luci-static/vantage/logo.svg|htdocs/luci-static/vantage/logo.svg|; s|(luci-theme-vantage/NOTICE)|(NOTICE)|' luci-theme-vantage/README.md
rm -rf vantage
# ── luci-theme-maofan：上游 packages/ 恰好只有 4 个包，整目录移进来 ──
# ── （luci-theme-maofan / luci-app-maofan / maofan-data / maofan-stun）； ──
# ── 另把根 README 与 docs/images 留进主题包（README 里的图是相对路径，图片不带就全断） ──
git clone --depth 1 https://github.com/huladabang/luci-theme-maofan maofan
mv -n maofan/packages/* ./
cp maofan/README.md luci-theme-maofan/
mkdir -p luci-theme-maofan/docs/images
cp maofan/docs/images/*.jpg luci-theme-maofan/docs/images/
rm -rf maofan
# luci-theme-lxinwrt 预编译的 htdocs 静态资源仅在 dist 分支
git clone --depth 1 -b dist https://github.com/52Lxcloud/luci-theme-lxinwrt
git_sparse_clone main https://github.com/kenzok78/luci-design-bundle luci-design-bundle luci-theme-design luci-app-design-config
git clone --depth 1 https://github.com/kenzok8/openwrt-tower openwrt-tower && mv -n openwrt-tower/*tower ./; rm -rf openwrt-tower
#git clone --depth 1 -b lede https://github.com/pymumu/luci-app-smartdns
#git clone --depth 1 https://github.com/Huangjoe123/luci-app-eqos
#git clone --depth 1 https://github.com/jerrykuku/lua-maxminddb
git clone --depth 1 https://github.com/sirpdboy/luci-app-partexp
git clone --depth 1 https://github.com/sbwml/luci-app-quickfile
git clone --depth 1 -b master https://github.com/UnblockNeteaseMusic/luci-app-unblockneteasemusic
git clone --depth 1 https://github.com/ophub/luci-app-amlogic amlogic && mv -n amlogic/luci-app-amlogic ./;rm -rf amlogic
git clone --depth 1 https://github.com/0x2196f3/luci-app-subconverter app-subconverter && cp -r app-subconverter/luci-app-subconverter ./;rm -rf app-subconverter
git clone --depth 1 https://github.com/linkease/istore && mv -n istore/luci/* ./; rm -rf istore
git clone --depth 1 https://github.com/linkease/nas-packages && mv -n nas-packages/network/services/{ddnsto,quickstart} ./; rm -rf nas-packages
git clone --depth 1 https://github.com/linkease/nas-packages-luci && mv -n nas-packages-luci/luci/{luci-app-ddnsto,luci-app-istorex,luci-app-quickstart} ./; rm -rf nas-packages-luci
# luci-app-ddnsto 自带一条指向绝对路径的 symlink（/usr/share/ddnsto/ddnsto-plugin.json），
# 在源码仓库里是悬空的，会让 GitHub Pages 的 tar --dereference 失败。改成相对链接，
# 设备上解析结果不变，仓库里也能解析。
[ -L luci-app-ddnsto/root/usr/share/linkease/apps.d/16-ddnsto.json ] && ln -sf ../../ddnsto/ddnsto-plugin.json luci-app-ddnsto/root/usr/share/linkease/apps.d/16-ddnsto.json
#git clone --depth 1 https://github.com/messense/aliyundrive-webdav aliyundrive && mv -n aliyundrive/openwrt/* ./ ; rm -rf aliyundrive
#git clone --depth 1 https://github.com/sbwml/luci-app-alist openwrt-alist && mv -n openwrt-alist/alist ./ ; rm -rf openwrt-alist
git clone --depth 1 https://github.com/sbwml/luci-app-openlist2 oplist && mvdir oplist
#git clone --depth 1 -b lua https://github.com/sbwml/luci-app-alist openwrt-alist1 && mv -n openwrt-alist1/luci-app-alist ./ ; rm -rf openwrt-alist1
git clone --depth 1 https://github.com/lisaac/luci-app-dockerman dockerman && mv -n dockerman/applications/* ./; rm -rf dockerman
git clone --depth 1 https://github.com/kenzok8/luci-app-openclaw
git clone --depth 1 https://github.com/huladabang/luci-app-device-gateway
git clone --depth 1 https://github.com/shamisen-dev/luci-app-autosign
git clone --depth 1 https://github.com/kenzok8/litte && mv -n litte/luci-theme-atmaterial_new ./ ; rm -rf litte
git clone --depth 1 https://github.com/sirpdboy/luci-app-ddns-go ddnsgo && mv -n ddnsgo/luci-app-ddns-go ./; rm -rf ddnsgo
# ── luci-app-ddns-go 上游补丁：网页勾选启用/重置密码后服务起不来 ──
# ── 上游 sirpdboy/luci-app-ddns-go 未修，靠补丁持久化，避免每次同步被冲掉 ──
patch -p1 -E --forward --no-backup-if-mismatch < "$GITHUB_WORKSPACE/.github/diy/luci-app-ddns-go.patch" || echo "⚠️ luci-app-ddns-go 补丁未应用"
git clone --depth 1 https://github.com/kenzok8/wall && mv -n wall/UnblockNeteaseMusic wall/ddns-go wall/gost wall/smartdns wall/adguardhome wall/filebrowser ./ ; rm -rf wall
#git clone --depth 1 -b openwrt-18.06 https://github.com/immortalwrt/luci && mv -n luci/applications/{luci-app-gost,luci-app-filebrowser} ./ && rm -rf luci
git clone --depth 1 https://github.com/immortalwrt/packages && mv -n packages/lang/lua-maxminddb ./ ; rm -rf packages

sed -i \
-e 's?include \.\./\.\./\(lang\|devel\)?include $(TOPDIR)/feeds/packages/\1?' \
-e 's?2. Clash For OpenWRT?3. Applications?' \
-e 's?\.\./\.\./luci.mk?$(TOPDIR)/feeds/luci/luci.mk?' \
-e 's/ca-certificates/ca-bundle/' \
*/Makefile

# ── BuildPackage 注册守卫（#562/#563）：官方 luci.mk（19.07 起均是）──
# ── 会把 $(PKG_NAME) 收进 LUCI_BUILD_PACKAGES 并在结尾统一注册； ──
# ── 没有这套机制的老版/fork luci.mk 只能靠 Makefile 自己的 eval 行。 ──
# ── 直接删 eval 行，老 luci 用户的包会整个消失（#563）；保留原样， ──
# ── 新 luci 下又会重复注册、menuconfig 出现两条（#562）。改为加守卫： ──
# ── LUCI_BUILD_PACKAGES 已含本包时跳过 eval，否则照常注册。幂等： ──
# ── 守卫行以 $(if 开头，不会命中下面规则、不会被重复包裹。 ──
sed -i \
-e 's|^\$(eval \$(call BuildPackage,\([A-Za-z0-9_+.-]*\)))$|$(if $(filter \1,$(LUCI_BUILD_PACKAGES)),,$(eval $(call BuildPackage,\1)))|' \
-e 's|^\$(eval \$(call BuildPackage,\$(PKG_NAME)))$|$(if $(filter $(PKG_NAME),$(LUCI_BUILD_PACKAGES)),,$(eval $(call BuildPackage,$(PKG_NAME))))|' \
luci-theme-atmaterial_new/Makefile \
luci-app-smartdns/Makefile \
luci-app-gost/Makefile \
luci-app-fileassistant/Makefile \
luci-app-eqos/Makefile \
luci-app-easymesh/Makefile \
luci-app-advanced/Makefile \
luci-app-adguardhome/Makefile \
luci-app-openclaw/Makefile

sed -i 's/luci-lib-ipkg/luci-base/g' luci-app-store/Makefile
sed -i 's/+dockerd/+dockerd +cgroupfs-mount/' luci-app-docker*/Makefile
sed -i 's/PKG_VERSION:=v/PKG_VERSION:=/' luci-app-dockerman/Makefile
sed -i '$i /etc/init.d/dockerd restart &' luci-app-docker*/root/etc/uci-defaults/*
#sed -i 's/+libcap /+libcap +libcap-bin /' luci-app-openclash/Makefile
sed -i 's/\(+luci-compat\)/\1 +luci-theme-argon/' luci-app-argon-config/Makefile
sed -i 's/\(+luci-compat\)/\1 +luci-theme-design/' luci-app-design-config/Makefile
sed -i 's/\(+luci-compat\)/\1 +luci-theme-argone/' luci-app-argone-config/Makefile
sed -i '/entry({"admin", "nas"}, firstchild(), "NAS", 45).dependent = false/d; s/entry({"admin", "network", "eqos"}, cbi("eqos"), _("EQoS"))/entry({"admin", "network", "eqos"}, cbi("eqos"), _("EQoS"), 121).dependent = true/' luci-app-eqos/luasrc/controller/eqos.lua

# ── 提前保存各包的上游最新 commit 信息（在删除 .git 之前）──
echo "保存上游 commit 信息..."
: > /tmp/upstream_commit_msgs.txt
for dir in */; do
    pkg="${dir%/}"
    [ -d "$pkg/.git" ] || continue
    msg=$(git -C "$pkg" log -1 --pretty=format:'%s' 2>/dev/null)
    [ -n "$msg" ] && printf '%s|%s\n' "$pkg" "$msg" >> /tmp/upstream_commit_msgs.txt
done
echo "已保存 $(wc -l < /tmp/upstream_commit_msgs.txt) 个包的 commit 信息"

rm -f luci-app-openclaw/CHANGELOG.md luci-app-openclaw/LICENSE luci-app-openclaw/.gitignore luci-app-openclaw/VERSION
rm -rf ./*/.git ./*/.gitattributes ./*/.svn ./*/.github ./*/.gitignore create_acl_for_luci.err create_acl_for_luci.ok create_acl_for_luci.warn
rm -rf adguardhome/patches
exit 0
