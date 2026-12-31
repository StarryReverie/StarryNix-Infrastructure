{ lib, efLib, ... }:
{
  computation = { requisites, extensions, ... }: {
    effects."nixos" = { config, pkgs, ... }: {
      fonts.packages = [
        pkgs.noto-fonts
        pkgs.noto-fonts-cjk-sans-static
        pkgs.open-sans

        pkgs.libertinus
        pkgs.noto-fonts-cjk-serif-static

        pkgs.cascadia-code
        pkgs.maple-mono.NL-NF-CN-unhinted
        pkgs.source-code-pro

        pkgs.nerd-fonts.symbols-only
        pkgs.noto-fonts-color-emoji
      ];

      fonts.fontDir.enable = true;

      fonts.fontconfig = {
        enable = true;
        localConf = ''
          <?xml version="1.0"?>
          <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
          <fontconfig>
            <!-- Default settings -->

            <!-- Default settings for system-ui -->
            <match target="pattern">
              <test name="family">
                <string>system-ui</string>
              </test>
              <edit name="family" mode="prepend" binding="strong">
                <string>sans-serif</string>
              </edit>
            </match>

            <!-- Default settings for sans-serif -->
            <match target="pattern">
              <test name="family">
                <string>sans-serif</string>
              </test>
              <edit name="family" mode="prepend" binding="strong">
                <string>Noto Sans CJK SC</string>
                <string>Open Sans</string>
                <string>Noto Color Emoji</string>
              </edit>
            </match>

            <!-- Default settings for serif -->
            <match target="pattern">
              <test name="family">
                <string>serif</string>
              </test>
              <edit name="family" mode="prepend" binding="strong">
                <string>Noto Serif CJK SC</string>
                <string>Libertinus Serif</string>
                <string>Noto Color Emoji</string>
              </edit>
            </match>

            <!-- Default settings for monospace -->
            <match target="pattern">
              <test name="family">
                <string>monospace</string>
              </test>
              <edit name="family" mode="prepend" binding="strong">
                <string>Noto Sans Mono CJK SC</string>
                <string>Symbols Nerd Font</string>
                <string>Noto Color Emoji</string>
              </edit>
            </match>



            <!-- Region specific settings -->

            <!-- Settings for zh-HK -->
            <match target="pattern">
              <test name="lang">
                <string>zh-HK</string>
              </test>
              <test name="family">
                <string>Noto Sans CJK SC</string>
              </test>
              <edit name="family" binding="strong">
                <string>Noto Sans CJK HK</string>
              </edit>
            </match>

            <match target="pattern">
              <test name="lang">
                <string>zh-HK</string>
              </test>
              <test name="family">
                <string>Noto Serif CJK SC</string>
              </test>
              <edit name="family" binding="strong">
                <string>Noto Serif CJK HK</string>
              </edit>
            </match>

            <match target="pattern">
              <test name="lang">
                <string>zh-HK</string>
              </test>
              <test name="family">
                <string>Noto Sans Mono CJK SC</string>
              </test>
              <edit name="family" binding="strong">
                <string>Noto Sans Mono CJK HK</string>
              </edit>
            </match>

            <!-- Settings for zh-TW -->
            <match target="pattern">
              <test name="lang">
                <string>zh-TW</string>
              </test>
              <test name="family">
                <string>Noto Sans CJK SC</string>
              </test>
              <edit name="family" binding="strong">
                <string>Noto Sans CJK TC</string>
              </edit>
            </match>

            <match target="pattern">
              <test name="lang">
                <string>zh-TW</string>
              </test>
              <test name="family">
                <string>Noto Serif CJK SC</string>
              </test>
              <edit name="family" binding="strong">
                <string>Noto Serif CJK TC</string>
              </edit>
            </match>

            <match target="pattern">
              <test name="lang">
                <string>zh-TW</string>
              </test>
              <test name="family">
                <string>Noto Sans Mono CJK SC</string>
              </test>
              <edit name="family" binding="strong">
                <string>Noto Sans Mono CJK TC</string>
              </edit>
            </match>

            <!-- Settings for ja -->
            <match target="pattern">
              <test name="lang">
                <string>ja</string>
              </test>
              <test name="family">
                <string>Noto Sans CJK SC</string>
              </test>
              <edit name="family" binding="strong">
                <string>Noto Sans CJK JP</string>
              </edit>
            </match>

            <match target="pattern">
              <test name="lang">
                <string>ja</string>
              </test>
              <test name="family">
                <string>Noto Serif CJK SC</string>
              </test>
              <edit name="family" binding="strong">
                <string>Noto Serif CJK JP</string>
              </edit>
            </match>

            <match target="pattern">
              <test name="lang">
                <string>ja</string>
              </test>
              <test name="family">
                <string>Noto Sans Mono CJK SC</string>
              </test>
              <edit name="family" binding="strong">
                <string>Noto Sans Mono CJK JP</string>
              </edit>
            </match>

            <!-- Settings for ko -->
            <match target="pattern">
              <test name="lang">
                <string>ko</string>
              </test>
              <test name="family">
                <string>Noto Sans CJK SC</string>
              </test>
              <edit name="family" binding="strong">
                <string>Noto Sans CJK KR</string>
              </edit>
            </match>

            <match target="pattern">
              <test name="lang">
                <string>ko</string>
              </test>
              <test name="family">
                <string>Noto Serif CJK SC</string>
              </test>
              <edit name="family" binding="strong">
                <string>Noto Serif CJK KR</string>
              </edit>
            </match>

            <match target="pattern">
              <test name="lang">
                <string>ko</string>
              </test>
              <test name="family">
                <string>Noto Sans Mono CJK SC</string>
              </test>
              <edit name="family" binding="strong">
                <string>Noto Sans Mono CJK KR</string>
              </edit>
            </match>



            <!-- Settings for English -->
            <match target="pattern">
              <test name="lang" compare="contains">
                <string>en</string>
              </test>
              <test name="family" compare="contains">
                <string>Noto Sans CJK</string>
              </test>
              <edit name="family" mode="prepend" binding="strong">
                <string>Open Sans</string>
              </edit>
            </match>

            <match target="pattern">
              <test name="lang" compare="contains">
                <string>en</string>
              </test>
              <test name="family" compare="contains">
                <string>Noto Serif CJK</string>
              </test>
              <edit name="family" mode="prepend" binding="strong">
                <string>Libertinus Serif</string>
              </edit>
            </match>



            <!-- Settings for coding fonts -->
            <match target="pattern">
              <test name="family" compare="contains">
                <string>Noto Sans Mono CJK</string>
              </test>
              <edit name="family" mode="prepend" binding="strong">
                <string>Maple Mono NL NF CN</string>
              </edit>
            </match>
          </fontconfig>
        '';
      };
    };
  };
}
