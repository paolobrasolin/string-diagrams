# string-diagrams

[![CTAN release][ctan-shield]][ctan-link]
[![GitHub release][release-shield]][release-link]
[![Project licence][licence-shield]][licence-link]

[ctan-shield]: https://img.shields.io/ctan/v/string-diagrams?label=CTAN
[ctan-link]: https://ctan.org/pkg/string-diagrams
[release-shield]: https://img.shields.io/github/v/release/paolobrasolin/string-diagrams?display_name=release
[release-link]: https://github.com/paolobrasolin/string-diagrams/releases/
[licence-shield]: https://img.shields.io/github/license/paolobrasolin/string-diagrams
[licence-link]: https://www.latex-project.org/lppl.txt

A LaTeX package that draws string diagrams with TikZ.

Try it on the [project site](https://paolobrasolin.github.io/string-diagrams/): its examples compile in your browser.

## Installation

You need a LaTeX distribution with TikZ, from TeX Live 2023 or later.

With TeX Live, run `tlmgr install string-diagrams`, or select `string-diagrams` in the GUI.

You can also install it by hand: download the package from its [CTAN page](https://www.ctan.org/pkg/string-diagrams), unzip it, run `tex string-diagrams.ins` to generate `string-diagrams.sty`, and put that file next to your document.

The development version is in this repository. Generate `string-diagrams.sty` from a checkout in the same way. With Nix, you can also take it from the flake, where it replaces the copy in TeX Live:

```nix
# inputs.string-diagrams.url = "github:paolobrasolin/string-diagrams";
pkgs.texliveSmall.withPackages (ps: [
  inputs.string-diagrams.packages.${pkgs.stdenv.hostPlatform.system}.default
])
```

## Usage

Read the [manual](http://mirrors.ctan.org/graphics/pgf/contrib/string-diagrams/string-diagrams.pdf).

## Contributing

Ideas and bug reports are welcome on the [issue tracker](https://github.com/paolobrasolin/string-diagrams/issues), and so are [pull requests](https://github.com/paolobrasolin/string-diagrams/pulls). The [contributing guide](https://github.com/paolobrasolin/string-diagrams/blob/main/CONTRIBUTING.md) explains how to build and test the package.

## License

This project is licensed under the LPPL-1.3c License.

## Acknowledgements

Special gratitude goes to [tetrapharmakon](https://github.com/tetrapharmakon), who co-wrote this project's [first iteration](https://github.com/tetrapharmakon/moirai), and to [iwilare](https://github.com/iwilare), who extended it in their own fork. I fondly remember our discussions at the Laboratory for Compositional Systems and Methods in Tallinn, in the spring of 2023: without them, this project simply wouldn't be.
