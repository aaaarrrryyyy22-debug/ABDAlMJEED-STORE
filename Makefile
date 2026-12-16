
.RECIPEPREFIX := >

TITLE := ABDAlMJEED STORE
VERSION := 1.00
TITLE_ID := ABDM00001
CONTENT_ID := IV0000-ABDM00001_00-ABDMJEEDSTORE00

TOOLCHAIN := $(OO_PS4_TOOLCHAIN)
BIN := $(TOOLCHAIN)/bin/linux

all: $(CONTENT_ID).pkg

build/main.o: src/main.cpp
> mkdir -p build
> clang++ --target=x86_64-pc-freebsd12-elf -fPIC -funwind-tables -c -isysroot $(TOOLCHAIN) -isystem $(TOOLCHAIN)/include -isystem $(TOOLCHAIN)/include/c++/v1 -o $@ $<

eboot.bin: build/main.o
> ld.lld -m elf_x86_64 -pie --script $(TOOLCHAIN)/link.x --eh-frame-hdr -L$(TOOLCHAIN)/lib -lc -lkernel -lc++ $(TOOLCHAIN)/lib/crt1.o build/main.o -o build/main.elf
> $(BIN)/create-fself -in=build/main.elf -out=build/main.oelf --eboot "eboot.bin" --paid 0x3800000000000011

sce_sys/param.sfo: Makefile
> mkdir -p sce_sys
> $(BIN)/PkgTool.Core sfo_new $@
> $(BIN)/PkgTool.Core sfo_setentry $@ APP_TYPE --type Integer --maxsize 4 --value 1
> $(BIN)/PkgTool.Core sfo_setentry $@ APP_VER --type Utf8 --maxsize 8 --value '$(VERSION)'
> $(BIN)/PkgTool.Core sfo_setentry $@ CATEGORY --type Utf8 --maxsize 4 --value gd
> $(BIN)/PkgTool.Core sfo_setentry $@ CONTENT_ID --type Utf8 --maxsize 48 --value '$(CONTENT_ID)'
> $(BIN)/PkgTool.Core sfo_setentry $@ TITLE --type Utf8 --maxsize 128 --value '$(TITLE)'
> $(BIN)/PkgTool.Core sfo_setentry $@ TITLE_ID --type Utf8 --maxsize 12 --value '$(TITLE_ID)'
> $(BIN)/PkgTool.Core sfo_setentry $@ VERSION --type Utf8 --maxsize 8 --value '$(VERSION)'

pkg.gp4: eboot.bin sce_sys/param.sfo sce_sys/icon0.png
> $(BIN)/create-gp4 -out $@ --content-id=$(CONTENT_ID) --files "$^"

$(CONTENT_ID).pkg: pkg.gp4
> $(BIN)/PkgTool.Core pkg_build $< .

clean:
> rm -rf build eboot.bin pkg.gp4 $(CONTENT_ID).pkg sce_sys/param.sfo
