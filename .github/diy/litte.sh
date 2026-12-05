#!/bin/bash

# 版本提取函数
extract_version() {
    local repo_url="$1"
    local local_dir="$2"
    local pkg_name="$3"
    
    if [ -d "$local_dir" ]; then
        cd "$local_dir"
        if git rev-parse --git-dir > /dev/null 2>&1; then
            latest_tag=$(git describe --tags --abbrev=0 2>/dev/null | sed 's/^v//')
            if [ -n "$latest_tag" ]; then
                echo "提取到 $pkg_name 版本: $latest_tag"
                if [ -f "Makefile" ]; then
                    sed -i "s/PKG_VERSION:=.*/PKG_VERSION:=$latest_tag/" Makefile 2>/dev/null || true
                fi
            fi
        fi
        cd - > /dev/null
    fi
}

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

# 主要的包克隆逻辑
echo "开始克隆包..."

# ── luci-app-lucky 取 gdy666 官方版；lucky 二进制包从自有 wall 仓库取最新版（#564）──
git clone --depth 1 https://github.com/gdy666/luci-app-lucky lucik && rm -rf lucik/lucky && mv -n lucik luci-app-lucky; rm -rf lucik
mkdir -p luci-app-lucky
git_sparse_clone main https://github.com/kenzok8/wall wall-lucky lucky && mv -n lucky luci-app-lucky/
git clone --depth 1 https://github.com/sirpdboy/luci-app-netwizard app-netwizard && mv -n app-netwizard/*netwizard ./; rm -rf app-netwizard
git clone --depth 1 https://github.com/kiddin9/luci-app-dnsfilter
git clone --depth 1 https://github.com/yaof2/luci-app-ikoolproxy
#git clone --depth 1 https://github.com/ntlf9t/luci-app-easymesh
#git clone --depth 1 https://github.com/honwen/luci-app-aliddns
#git clone --depth 1 https://github.com/hubbylei/luci-app-clash
#git clone --depth 1 -b v5 https://github.com/kenzok78/luci-app-mosdns openwrt-mos1 && mv -n openwrt-mos1/mosdns ./; rm -rf openwrt-mos1
#git clone --depth 1 -b lede https://github.com/pymumu/luci-app-smartdns
#git clone --depth 1 -b openwrt-18.06 https://github.com/tty228/luci-app-wechatpush
git clone --depth 1 https://github.com/sirpdboy/luci-theme-opentopd
git clone --depth 1 https://github.com/derisamedia/luci-theme-alpha
git clone --depth 1 https://github.com/animegasan/luci-app-alpha-config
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
# ── luci-theme-vantage + luci-app-vantage + 3 个卫星包：上游仓库除五包外还有 docs/dev/ ──
# ── tests 等杂物，只把五个包目录移出来；另把 README/CHANGELOG/截图留进 ──
# ── 主题包（README 里的图是相对路径，截图不带就全断），README 只改 logo ──
# ── 与 NOTICE 两处路径 ──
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
git clone --depth 1 https://github.com/kenzok8/openwrt-daede openwrt-daede && cp -rf openwrt-daede/{dae,daed,luci-app-daede} ./; rm -rf openwrt-daede
git clone --depth 1 https://github.com/kenzok78/luci-theme-atmaterial_new
git clone --depth 1 https://github.com/kenzok78/luci-theme-argone
git clone --depth 1 https://github.com/kenzok78/luci-theme-tomato
git clone --depth 1 https://github.com/kenzok78/luci-app-argone-config
git clone --depth 1 https://github.com/kenzok78/luci-app-adguardhome
git clone --depth 1 https://github.com/kenzok78/luci-app-advanced
git clone --depth 1 https://github.com/kenzok78/luci-app-eqos
git clone --depth 1 https://github.com/kenzok78/luci-app-easymesh
git clone --depth 1 https://github.com/kenzok78/luci-app-fileassistant
git clone --depth 1 https://github.com/kenzok78/luci-app-filebrowser
git clone --depth 1 https://github.com/kenzok78/luci-app-guest-wifi
git clone --depth 1 https://github.com/kenzok78/luci-app-wechatpush
git clone --depth 1 https://github.com/kenzok78/luci-app-smartdns
git clone --depth 1 https://github.com/kenzok78/luci-theme-infinityfreedom ifit && mv -n ifit/luci-theme-ifit ./;rm -rf ifit
git clone --depth 1 https://github.com/kenzok78/luci-design-bundle design-bundle && mv -n design-bundle/*design ./; rm -rf design-bundle
git clone --depth 1 https://github.com/kenzok78/luci-app-amlogic amlogic && mv -n amlogic/luci-app-amlogic ./;rm -rf amlogic
git clone --depth 1 https://github.com/kenzok8/openwrt-clashoo openwrt-clashoo && mv -n openwrt-clashoo/*clashoo ./; rm -rf openwrt-clashoo
git clone --depth 1 -b v5 https://github.com/sbwml/luci-app-mosdns openwrt-mos && mv -n openwrt-mos/{luci-app-mosdns,mosdns,geo2txt} ./ && rm -rf openwrt-mos
git clone --depth 1 https://github.com/sirpdboy/luci-app-partexp
git clone --depth 1 https://github.com/sbwml/luci-app-quickfile
git clone --depth 1 -b master https://github.com/UnblockNeteaseMusic/luci-app-unblockneteasemusic
git clone --depth 1 https://github.com/linkease/istore && mv -n istore/luci/* ./; rm -rf istore
git clone --depth 1 https://github.com/0x2196f3/luci-app-subconverter app-subconverter && cp -r app-subconverter/luci-app-subconverter ./;rm -rf app-subconverter
git clone --depth 1 https://github.com/linkease/nas-packages && mv -n nas-packages/network/services/{ddnsto,quickstart} ./; rm -rf nas-packages
git clone --depth 1 https://github.com/linkease/nas-packages-luci && mv -n nas-packages-luci/luci/{luci-app-ddnsto,luci-app-istorex,luci-app-quickstart} ./; rm -rf nas-packages-luci
# luci-app-ddnsto 自带一条指向绝对路径的 symlink（/usr/share/ddnsto/ddnsto-plugin.json），
# 在源码仓库里是悬空的，会让 GitHub Pages 的 tar --dereference 失败。改成相对链接，
# 设备上解析结果不变，仓库里也能解析。
[ -L luci-app-ddnsto/root/usr/share/linkease/apps.d/16-ddnsto.json ] && ln -sf ../../ddnsto/ddnsto-plugin.json luci-app-ddnsto/root/usr/share/linkease/apps.d/16-ddnsto.json
git clone --depth 1 https://github.com/messense/aliyundrive-webdav aliyundrive && mv -n aliyundrive/openwrt/* ./ ; rm -rf aliyundrive
git clone --depth 1 -b lua https://github.com/sbwml/luci-app-alist openwrt-alist1 && mv -n openwrt-alist1/luci-app-alist ./ ; rm -rf openwrt-alist1
git clone --depth 1 https://github.com/lisaac/luci-app-dockerman dockerman && mv -n dockerman/applications/* ./; rm -rf dockerman
git clone --depth 1 https://github.com/vernesong/OpenClash && mv -n OpenClash/luci-app-openclash ./; rm -rf OpenClash
git clone --depth 1 https://github.com/kenzok8/luci-app-openclaw
git clone --depth 1 https://github.com/huladabang/luci-app-device-gateway
#git clone --depth 1 https://github.com/kenzok8/litte && mv -n litte/luci-theme-atmaterial_new litte/luci-theme-tomato ./ ; rm -rf litte
# wall 里除 sing-box 外全部保留；sing-box 改由下方 VIKINGYFY 与 luci-app-homeproxy 成对提供
git clone --depth 1 https://github.com/kenzok8/wall && rm -rf wall/sing-box && mv -n wall/* ./ ; rm -rf wall
[ -f ucl/Makefile ] && sed -i \
  -e 's/^PKG_SOURCE_URL:=.*/PKG_SOURCE_URL:=https:\/\/codeload.github.com\/kenzok8\/ucl\/tar.gz\/v$(PKG_VERSION)?/' \
  -e 's/^[[:space:]]*URL:=.*/  URL:=https:\/\/github.com\/kenzok8\/ucl/' \
  ucl/Makefile
#git clone --depth 1 -b v5 https://github.com/sbwml/openwrt_helloworld daed-luci && mv -n daed-luci/luci-app-daed ./; rm -rf daed-luci
git clone --depth 1 https://github.com/sirpdboy/luci-app-ddns-go ddnsgo && mv -n ddnsgo/luci-app-ddns-go ./; rm -rf ddnsgo
git clone --depth 1 -b main https://github.com/Openwrt-Passwall/openwrt-passwall passwall1 && mv -n passwall1/luci-app-passwall  ./; rm -rf passwall1
git clone --depth 1 https://github.com/Openwrt-Passwall/openwrt-passwall2 passwall2 && mv -n passwall2/luci-app-passwall2 ./;rm -rf passwall2
git clone --depth 1 https://github.com/fw876/helloworld && mv -n helloworld/{luci-app-ssr-plus,shadow-tls} ./ ; rm -rf helloworld
git clone --depth 1 https://github.com/immortalwrt/packages && mv -n packages/net/cdnspeedtest ./ ; rm -rf packages
git clone --depth 1 https://github.com/immortalwrt/packages && mv -n packages/lang/lua-maxminddb ./ ; rm -rf packages
#git clone --depth 1 -b openwrt-18.06 https://github.com/immortalwrt/luci && mv -n luci/applications/{luci-app-gost,luci-app-filebrowser} ./ && rm -rf luci
git clone --depth 1 https://github.com/nikkinikki-org/OpenWrt-momo OpenWrt-momo && mv -n OpenWrt-momo/*momo ./ ; rm -rf OpenWrt-momo
git clone --depth 1 https://github.com/nikkinikki-org/OpenWrt-nikki OpenWrt-nikki && mv -n OpenWrt-nikki/*nikki ./ ; rm -rf OpenWrt-nikki
git clone --depth 1 https://github.com/muink/openwrt-fchomo openwrt-fchomo && mv -n openwrt-fchomo/*homo ./ ; rm -rf openwrt-fchomo
# luci-app-homeproxy 与 sing-box 必须成对取自同一上游：新版 luci 运行时会硬校验 sing-box >= 1.15，
# 且依赖其 1.15 配置项与 DNS TCP 补丁，配置 wall 的 1.14.x 会导致插件无法启动
git_sparse_clone main https://github.com/VIKINGYFY/packages vk-packages luci-app-homeproxy sing-box
git clone --depth 1 https://github.com/muink/openwrt-fchomo openwrt-fchomo && mv -n openwrt-fchomo/*homo ./ ; rm -rf openwrt-fchomo
git clone --depth 1 https://github.com/sirpdboy/luci-theme-kucat openwrt-kucat && mv -n openwrt-kucat/luci-theme-kucat ./ ; rm -rf openwrt-kucat
#git clone --depth 1 https://github.com/QiuSimons/luci-app-honk wrt-honk && mv -n wrt-honk/*honk ./ ; rm -rf wrt-honk
git clone --depth 1 https://github.com/kenzok8/openwrt-honk openwrt-honk && mv -n openwrt-honk/*honk ./; rm -rf openwrt-honk
git clone --depth 1 https://github.com/AngelaCooljx/luci-theme-material3
git clone --depth 1 https://github.com/sbwml/luci-app-openlist2 oplist && mvdir oplist
git clone --depth 1 https://github.com/immortalwrt/luci && mv -n luci/applications/{luci-app-dae,luci-app-diskman,luci-app-filebrowser-go,luci-app-microsocks,luci-app-openlist,luci-app-qbittorrent,luci-app-snmpd,luci-app-transmission,luci-app-v2raya,luci-app-watchcat,luci-app-eoip} ./ ; rm -rf luci
#git clone --depth 1 https://github.com/immortalwrt/luci && mv -n luci/applications/{luci-app-argon-config,luci-app-dae,luci-app-daed,luci-app-diskman,luci-app-filebrowser-go,luci-app-filebrowser,luci-app-gost,luci-app-microsocks,luci-app-openlist,luci-app-qbittorrent,luci-app-snmpd,luci-app-smartdns,luci-app-transmission,luci-app-v2raya,luci-app-watchcat,luci-app-eoip,luci-app-smartdns} ./ ; rm -rf luci

# Remove conflicting i18n packages that cause opkg install errors
rm -rf luci-i18n-* 2>/dev/null || true

echo "完成包克隆"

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

# 原有的 sed 处理逻辑
sed -i \
-e 's?include \.\./\.\./\(lang\|devel\)?include $(TOPDIR)/feeds/packages/\1?' \
-e 's?2. Clash For OpenWRT?3. Applications?' \
-e 's?\.\./\.\./luci.mk?$(TOPDIR)/feeds/luci/luci.mk?' \
-e 's/ca-certificates/ca-bundle/' \
*/Makefile

sed -i 's/luci-lib-ipkg/luci-base/g' luci-app-store/Makefile
sed -i 's/+dockerd/+dockerd +cgroupfs-mount/' luci-app-docker*/Makefile
sed -i 's/PKG_VERSION:=v/PKG_VERSION:=/' luci-app-dockerman/Makefile
sed -i '$i /etc/init.d/dockerd restart &' luci-app-docker*/root/etc/uci-defaults/*
sed -i 's/+libcap /+libcap +libcap-bin /' luci-app-openclash/Makefile
# sing-box 1.15 把 independent_cache / store_rdrc 从警告升级为 FATAL，momo 默认值仍开启会导致内核启动失败
sed -i -e "s/option 'dns_independent_cache' '1'/option 'dns_independent_cache' '0'/" \
       -e "s/option 'cache_store_rdrc' '1'/option 'cache_store_rdrc' '0'/" momo/files/momo.conf
sed -i 's/\(+luci-compat\)/\1 +luci-theme-argon/' luci-app-argon-config/Makefile
sed -i 's/\(+luci-compat\)/\1 +luci-theme-design/' luci-theme-design-config/Makefile
sed -i 's/\(+luci-compat\)/\1 +luci-theme-argone/' luci-app-argone-config/Makefile

# Keep only Chinese language files, remove other languages
for dir in */po; do
  [ -d "$dir" ] || continue
  keep="zh_Hans zh_Hant zh-cn zh_CN"
  for lang in $dir/*/; do
    [ -d "$lang" ] || continue
    langname=$(basename "$lang")
    if ! echo "$keep" | grep -q "$langname"; then
      rm -rf "$lang"
    fi
  done
done

rm -f luci-app-openclaw/CHANGELOG.md luci-app-openclaw/LICENSE luci-app-openclaw/.gitignore luci-app-openclaw/VERSION
rm -rf ./*/.git ./*/.gitattributes ./*/.svn ./*/.github ./*/.gitignore create_acl_for_luci.err create_acl_for_luci.ok create_acl_for_luci.warn
sed -i '/entry({"admin", "nas"}, firstchild(), "NAS", 45).dependent = false/d; s/entry({"admin", "network", "eqos"}, cbi("eqos"), _("EQoS"))/entry({"admin", "network", "eqos"}, cbi("eqos"), _("EQoS"), 121).dependent = true/' luci-app-eqos/luasrc/controller/eqos.lua
sed -i \
-e 's?include \.\./\.\./\(lang\|devel\)?include $(TOPDIR)/feeds/packages/\1?' \
-e 's?\.\./\.\./luci.mk?$(TOPDIR)/feeds/luci/luci.mk?' \
*/Makefile

rm -rf ./*/.git ./*/.gitattributes ./*/.svn ./*/.github ./*/.gitignore

echo "脚本执行完成"
exit 0
