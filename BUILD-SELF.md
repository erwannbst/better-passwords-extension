# Build perso (fork `self-built`)

Ce fork se compile entièrement en local, sans rien télécharger ni mettre à jour depuis l'auteur.

- **Base** : `companion-v2.6.0` (`7cea6ff`), qui contient `extension-v2.9.2`.
- **Mises à jour coupées** : l'app compagnon n'a ni flux Sparkle ni clé de mise à jour (`Resources/Info.plist`). Ni Sparkle ni l'agent ne vont plus voir `betterpasswords.app`.
- **Liens** : les commandes d'installation, la doc et « télécharger l'app » pointent vers ce fork, sur la branche `self-built`. Seuls les signalements de bug vont encore au projet d'origine.
- **Versions figées** : `bun.lock` (avec hashes d'intégrité, `--frozen-lockfile`), `Package.resolved` (Sparkle 2.10.0 @ `eef1a53`, `--only-use-versions-from-resolved-file`), Bun 1.3.1. `scripts/build-self.sh` refuse de compiler si l'une de ces versions change.
- **ID de l'extension** : on garde la clé publique d'origine (`ocongmkplhijgajnipnhhggfcjfdilgj`). C'est seulement un identifiant : une extension non empaquetée ne se met jamais à jour toute seule. N'installe pas en plus la version du Chrome Web Store.

## Compiler

```sh
scripts/build-self.sh            # signe avec la 1re identité du trousseau
```

## Installer

1. **Extension** : `chrome://extensions` → Mode développeur → *Charger l'extension non empaquetée* → `apps/extension/.output/chrome-mv3`.
2. **App** : copie `apps/companion/dist/Better Passwords.app` dans `/Applications`, lance-la, puis suis l'assistant (Accessibilité, éléments de connexion, Contacts pour Hide My Email). L'app écrit elle-même les fichiers de messagerie native de chaque navigateur, donc `setup-mac.sh` est inutile.

## Mettre à jour (quand tu le décides)

```sh
git fetch upstream --tags
git log --oneline self-built..companion-vX.Y.Z      # ce qui a changé
git diff self-built...companion-vX.Y.Z -- apps packages bun.lock apps/companion/Package.resolved
git rebase companion-vX.Y.Z                          # puis relire, ajuster les pins de build-self.sh
scripts/build-self.sh
```

Après une recompilation, recharge l'extension dans Chrome et remplace l'app dans `/Applications`. Si macOS redemande l'Accessibilité, c'est normal : la signature a changé.
