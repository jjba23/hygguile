#
# spec file for package hygguile
#
# Copyright (c) 2026 SUSE LLC and contributors
#
# All modifications and additions to the file contributed by third parties
# remain the property of their copyright owners, unless otherwise agreed
# upon. The license for this file, and modifications and additions to the
# file, is the same license as for the pristine package itself (unless the
# license for the pristine package is not an Open Source License, in which
# case the license is the MIT License). An "Open Source License" is a
# license that conforms to the Open Source Definition (Version 1.9)
# published by the Open Source Initiative.

# Please submit bugfixes or comments via http://bugs.opensuse.org/
#

# Scheme sources plus a bash launcher: there is no compiled binary to
# debug, so the empty -debugsource package is skipped.
%global debug_package %{nil}

Name:           hygguile
Version:        2.7.6
Release:        0
Summary:        Accessible server-rendered UI components for Guile Scheme
License:        MIT
URL:            https://github.com/jjba23/hygguile
Source0:        %{name}-%{version}.tar.gz
BuildRequires:  pkgconfig(guile-3.0)
BuildRequires:  guile-lib
BuildRequires:  guile-uuid
BuildRequires:  veritas
Requires:       guile
Requires:       guile-lib
Requires:       guile-uuid

# NOTE: guile-lib, guile-uuid are not packaged in openSUSE yet.  Build them first
# (from a devel project if needed) before this package.
# veritas is produced by the same packaging batch; build it first.

%description
Hygguile builds accessible, server-rendered user interfaces from
S-expressions: components, layouts and helpers that emit HTML, so a Guile
web application can render its pages without a JavaScript framework.

%prep
%autosetup -n %{name}-%{version}

%build
# Nothing to build: the program is Scheme sources plus a launcher, and
# the sources are byte-compiled during %install so that they land in
# the interpreter's compiled-module directory.

%install
# Both directories are asked of Guile's pkg-config file rather than
# assumed, so the modules land where this distribution's Guile looks
# for them.
SITE_DIR="%{buildroot}$(pkg-config --variable=sitedir guile-3.0)"
CCACHE_DIR="%{buildroot}$(pkg-config --variable=siteccachedir guile-3.0)"

mkdir -p "$SITE_DIR/hygguile" "$CCACHE_DIR/hygguile"
cp -r src/hygguile/. "$SITE_DIR/hygguile/"

# Byte-compile every module so that loading it does not compile it
# again on first use.
find "$SITE_DIR/hygguile" -name '*.scm' | while read -r scm_file; do
  rel_path="${scm_file#$SITE_DIR/}"
  go_file="$CCACHE_DIR/${rel_path%.scm}.go"
  mkdir -p "$(dirname "$go_file")"
  guild compile -L "$SITE_DIR" -o "$go_file" "$scm_file"
done

%check
VERITAS_TEST_TYPE=unit VERITAS_RUN_BENCHMARKS=false guile -L ./src -L ./test -c '((@ (veritas runner) run-tests))'

%files
%license COPYING
%doc README.org
%dir %{_datadir}/guile
%dir %{_datadir}/guile/site
%dir %{_datadir}/guile/site/3.0
%{_datadir}/guile/site/3.0/hygguile
%dir %{_libdir}/guile
%dir %{_libdir}/guile/3.0
%dir %{_libdir}/guile/3.0/site-ccache
%{_libdir}/guile/3.0/site-ccache/hygguile

%changelog
* Mon Dec 07 2026 Josep Bigorra <jjbigorra@gmail.com> - 2.10.3
- Pin Guix master and the channel that carries jointhefreeworld 2.0.14, and relock the flake inputs.
* Mon Dec 07 2026 Josep Bigorra <jjbigorra@gmail.com> - 2.10.2
- A themed colour declaration now carries the property name the stylesheet publishes, so an inline token override lands on a name the page already defines, instead of on one only the caller ever read. The container family gets the spec every other component module already had, and a new integration suite composes a whole page and checks what no single component can keep: one title and one top heading, ids nobody reuses, labels bound to fields that exist, and markup a browser reads as HTML. maak test runs both suites, so both are in the gate and in CI.
* Mon Dec 07 2026 Josep Bigorra <jjbigorra@gmail.com> - 2.10.1
- Carry guile-veritas 1.6.8 and Olive CSS 2.3.1 without changing the framework. Veritas' eight releases since 1.6.0 are documentation, CI and channel pins, so the suite runs on the same API with a newer bug-fix line behind it; Olive CSS 2.3.1 alters its README diagram and one escaped at-sign in a docstring, and the stylesheet it ships is byte-identical to 2.3.0's. The suite and the WCAG contrast gate are green on the new pins.
* Thu Dec 03 2026 Josep Bigorra <jjbigorra@gmail.com> - 2.10.0
- The browser enhancement scripts are TypeScript in src/js and compile with esbuild into the checked-in resources/js; maak embed and maak build compile them first, maak typecheck checks them, and the suite refuses a compiled file that has drifted.
* Thu Dec 03 2026 Josep Bigorra <jjbigorra@gmail.com> - 2.9.3
- Finish the move to GitHub: Olive CSS, maak, veritas, guix-jointhefreeworld, WikiMusic, LucidPlan and Byggsteg links now point at GitHub, and the README's keynote and demo films are regenerated so they no longer show the Codeberg hero or the old LGPL badge.
* Thu Dec 03 2026 Josep Bigorra <jjbigorra@gmail.com> - 2.9.2
- Point every hygguile reference -- clone command, issues, raw assets, Guix snippet, packaging metadata, Docker label, Nix homepage and the showcase's own links -- at github.com/jjba23/hygguile; other projects' Codeberg links stay put.
* Thu Dec 03 2026 Josep Bigorra <jjbigorra@gmail.com> - 2.9.1
- Prune the demo stylesheet from the pages that render, so the hero, cards, buttons, palette and focus states keep their rules; fail the build when a class the full Olive sheet defines is dropped.
* Thu Dec 03 2026 Josep Bigorra <jjbigorra@gmail.com> - 2.9.0
- The showcase and the onboarding example now read a stylesheet pruned to the classes the components and the two demonstrated pages name: `maak olive-css' fetches the pinned Olive CSS release (2.3.0), keeps `resources/css/olive.min.css` whole for the projects that copy it, and writes `resources/css/olive.showcase.min.css` from `src', `showcase' and `examples' -- 12 KB of rules where the two pages used to carry 9 MB -- and `render-pages' puts that copy beside them.  The build refuses to write the sheet while a page asks for an opacity step Olive CSS does not generate, naming the class and the steps there are.
* Wed Dec 02 2026 Josep Bigorra <jjbigorra@gmail.com> - 2.8.19
- The channel is pinned at jointhefreeworld 2.0.10, which carries guile-dokgen 0.23.8: a reference page asks for its manual's index once for the page rather than once per definition.
* Wed Dec 02 2026 Josep Bigorra <jjbigorra@gmail.com> - 2.8.18
- Every asset ~dokgen~ writes is copied beside the chapter, so a published API reference no longer 404s on ~dokgen-index.json~ and ~dokgen-mermaid.js~.
* Wed Dec 02 2026 Josep Bigorra <jjbigorra@gmail.com> - 2.8.17
- Builds against Guix master at ecbebf72 and the channel that carries jointhefreeworld 2.0.9; nothing else changed.
