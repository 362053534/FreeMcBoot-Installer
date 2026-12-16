
PKG_DATE=$(date '+[%Y-%m-%d]')
cp ../Changelog.md __base/Changelog.md
for subdir in 1965
do
    echo packing v$subdir into ../FMCB-$subdir.7z
    # FGOPL 由 CI 从 OPL 仓库 latest 预发布下载，仓库里不留静态副本。
    # 缺文件或不是 ELF 就说明下载没成功，直接中止，不许拿旧包凑数。
    for f in $subdir/INSTALL/BOOT/FGOPL-1.2.9.ELF $subdir/INSTALL/BOOT-HDD/FGOPL-1.2.9.ELF
    do
        if [ ! -s "$f" ] || [ "$(head -c 4 "$f" | od -An -tx1 | tr -d ' ')" != "7f454c46" ]
        then
            echo "ERROR: $f 缺失或不是 ELF，请先执行 Download latest FGOPL 步骤" >&2
            exit 1
        fi
    done
    NEWDIR="FMCBinst-$subdir-FGOPL"
    cp -r __base/ $NEWDIR/
    cp -r $subdir/INSTALL/ $NEWDIR/INSTALL/
    echo $SHA8>$NEWDIR/lang/commit.txt
    echo "title=FreeMcBoot v$subdir FGOPL" >$NEWDIR/title.cfg
    echo "boot=FMCBInstaller_EXFAT.elf">>$NEWDIR/title.cfg
    cp FMCBInstaller.elf $NEWDIR/
    cp FMCBInstaller_EXFAT.elf $NEWDIR/
    7z a -t7z -r ../FMCB-$subdir.7z $NEWDIR/*
done
