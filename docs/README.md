## 新しいMacのセットアップ

初期導入・age identityの復旧・chezmoiとNixの適用は、[セットアップ手順](setup.md)を参照してください。
完了後のpass/password-storeとGPGの移行は、[restore-pass.shの実行手順](restore-pass.md)を参照してください。既存YubiKeyを使う通常移行と、[全YubiKey喪失時の緊急復旧](setup.md#emergency-pass-recovery)を区別しています。

以下は既存環境の更新・保守手順です。

## コミット用の開発環境

フックは [nix/pre-commit.nix](../nix/pre-commit.nix) に定義します。
[git-hooks.nix](https://github.com/cachix/git-hooks.nix) が開発シェルの読み込み時に
ルートの `.pre-commit-config.yaml` を Nix ストアへのシンボリックリンクとして生成し、
[prek](https://prek.j178.dev/) の pre-commit フックを導入します。
生成ファイルは編集・コミットしません。新しい Mac では `scripts/setup.sh --apply` が導入と設定の検証も行います。

初回と `.envrc` 変更時は内容を確認してから、リポジトリのルートで実行します。

```sh
cd ~/.local/share/chezmoi
direnv allow
direnv exec . prek validate-config .pre-commit-config.yaml
just prek
```

`just prek` はリポジトリのルートで `direnv exec . prek run --all-files --show-diff-on-failure` を実行します。
`Justfile.tmpl` を更新したら、`chezmoi apply ~/Justfile` で反映してください。

旧設定からの移行時は、prek が従来の標準フックを置き換えます。
登録の確認には `git hook list pre-commit`、ステージ済みの変更の検査には `git hook run pre-commit` を使います。
引数なしの `prek validate-config` は Git が無視する設定を見落とすため、検証するファイル名を指定します。

direnv を使わずに導入する場合は、次のコマンドで設定の検証まで行えます。

```sh
nix develop ./nix --no-update-lock-file --command prek validate-config .pre-commit-config.yaml
```

### フックの更新と検証

`nix/flake.lock` でバージョンを固定します。リポジトリのルートで更新したい input を指定します。

| 更新対象 | コマンド |
| --- | --- |
| git-scrivener と共有する git-hooks.nix | `nix flake update git-hooks --flake ./nix` |
| prek、各検査ツールを含む nixpkgs | `nix flake update nixpkgs --flake ./nix` |

更新後は以下を実行します。

```sh
nix flake check ./nix   # just check でも同じ検証
just check-build
direnv exec . prek validate-config .pre-commit-config.yaml
just prek
```

- Betterleaks は `--all-files` 実行時もステージ済みの差分を検査します。メジャー更新時は [v1.10.1 の公式フック](https://github.com/betterleaks/betterleaks/blob/v1.10.1/.pre-commit-hooks.yaml) と更新先の定義を比較し、`nix/pre-commit.nix` のコマンドも見直してください。
- 新規ファイルの上限は 500 KiB（`--maxkb=500`）です。
- zizmor は [公式フック](https://github.com/zizmorcore/zizmor-pre-commit/blob/v1.33.1/.pre-commit-hooks.yaml) と同じ範囲のワークフロー、アクション、Dependabot、pre-commit の YAML を検査します。

[nix-direnv](https://github.com/nix-community/nix-direnv#flakes-support) は `nix/flake.nix`、`nix/flake.lock`、`nix/pre-commit.nix` の変更を監視します。
評価失敗時は古い環境にフォールバックしません。GUI からコミットする場合も更新後にターミナルで先に環境を読み込んでください。
フックの更新に `darwin-rebuild switch` は不要です。

## 自動更新  
[GitHub Actions](https://github.com/5h0utat0t2uka/dotfiles/blob/main/.github/workflows/nix-update-check.yml) で全てのinputを更新して `nix flake check`, `nix build` の確認を行い、エラーがなければ `flake.lock` を更新してPRを作成するので、マージ後にローカルにで取り込んで更新する  
``` sh
cd ~/.local/share/chezmoi/nix
git pull --ff-only
```
``` sh
just check
just check-build
just switch
```

## 手動更新  
各 `input` に対する確認と更新のコマンドは下記  
| 対象 | 更新 | 確認 |
| :--- | :--- | :--- |
| `nixpkgs` のみ | `nix flake update nixpkgs --flake ~/.local/share/chezmoi/nix` | `just check-build` |
| 特定の input | `nix flake update home-manager darwin nixvim --flake ~/.local/share/chezmoi/nix` | 〃 |
| 全ての input | `nix flake update --flake ~/.local/share/chezmoi/nix` | 〃 |

### `flake.lock` 更新後の検証と反映
``` sh
# 評価と検証
just check
# ビルドを検証
just check-build
# ビルドと反映
just switch
```

``` sh
# 問題あった場合は restore
git restore flake.lock
# ビルド後であれば restore 後に再ビルド・切り替え
just check-build
just switch

# 問題なければ
cd ~/.local/share/chezmoi
just prek
git add -- nix/flake.lock
git commit -m "update flake inputs"
```

### Determinate Nix の更新
現在のバージョンと更新情報を確認して、更新があれば実行

1. バージョンを確認
``` sh
❯ nix --version
nix (Determinate Nix 3.15.1) 2.33.0
```

2. 更新を確認
``` sh
❯ determinate-nixd version
Determinate Nixd daemon version: 3.15.1
Determinate Nixd client version: 3.15.1
Latest version: 3.17.1

A new version of Determinate Nix is available. Please update Determinate Nix using the command line:

    sudo determinate-nixd upgrade

Or re-run the Determinate package from https://dtr.mn/determinate-nix
For more information, see: https://dtr.mn/update
```

3. 更新を実行
``` sh
❯ sudo determinate-nixd upgrade
Upgrading Determinate Nixd... 
Upgrading Determinate Nix... 
Upgrading Nix to "/nix/store/rhxidj1q2l9y3v4ssn691l7f69gpayfg-determinate-nix-3.17.1" 
Restarting Determinate Nixd...
```

4. チェックとビルド・切り替え
```sh
just check
just check-build
just switch
```
``` sh
nix flake check /Users/shouta/.local/share/chezmoi/nix 
✅ formatter.aarch64-darwin (build skipped) 
✅ darwinConfigurations.A3112 (build skipped)
```

5. 反映を確認
``` sh
❯ nix --version
nix (Determinate Nix 3.17.1) 2.33.3
```

``` sh
❯ determinate-nixd version
Determinate Nixd daemon version: 3.17.1 
Determinate Nixd client version: 3.17.1 
You are running the latest version of Determinate Nix. 
```

``` sh
git tag -a snapshot-yyyy.mm.dd-1 -m "Update determinate"
git push origin --tags
```

> [!IMPORTANT]
> Determinateを更新後は`.github/workflows/nix-check.yml`の`[determinate-nix-action](https://github.com/DeterminateSystems/determinate-nix-action)`のバージョンのハッシュ値を確認して合わせる  

## ロールバック  
更新で問題があった場合以下のコマンドで前世代に戻す  
``` sh
sudo /run/current-system/sw/bin/darwin-rebuild --rollback
```

世代の一覧は下記で確認  
``` sh
sudo /run/current-system/sw/bin/darwin-rebuild --list-generations

# 出力例
48   2026-02-11 15:53:15
49   2026-02-11 16:07:22
50   2026-02-11 16:08:22
51   2026-02-11 16:21:58
52   2026-02-11 18:03:24   (current)
```

> [!IMPORTANT]
> シェルの起動にも問題がある場合、標準の `Terminal.app` を開いて、上部メニューから「Shell > New Command」を選択して`/bin/bash --noprofile --norc`を入力すると`bash`で起動する  

> [!IMPORTANT]
> `Run inside shell`は無効にする

## 署名
Secure Enclave を利用した Git の署名設定  

1. 新しい Mac に既存の Secure Enclave 鍵がないことを確認する  
``` sh
sc_auth list-ctk-identities -t ssh
```

2. 新しい Git 署名鍵を Secure Enclave に生成する  
``` sh
sc_auth create-ctk-identity \
  -l git-sign \
  -k p-256-ne \
  -t none
```

> [!NOTE]
> Touch ID を必須にしたい場合は `-t bio` にする

3. OpenSSH 用の key handle を取り出す  
一時ディレクトリで実行
``` sh
tmpdir="$(mktemp -d)"
cd "$tmpdir"

/usr/bin/ssh-keygen \
  -w /usr/lib/ssh-keychain.dylib \
  -K \
  -N ""
```

以下は空のまま Enter
``` text
Enter PIN for authenticator:
```

5. Git 署名用の名前で配置する  
``` sh
mkdir -p ~/.ssh

install -m 600 \
  id_ecdsa_sk_rk \
  ~/.ssh/id_git_sign

install -m 644 \
  id_ecdsa_sk_rk.pub \
  ~/.ssh/id_git_sign.pub
```

``` sh
/usr/bin/ssh-keygen -lf ~/.ssh/id_git_sign.pub
```

``` sh
cd
rm -rf "$tmpdir"
```

6. GitHub に新しい公開鍵を Signing Key として追加する
GitHub の「Settings」から SSH and GPG keys > New SSH key で以下の内容を「Signing Key」として登録
``` sh
pbcopy < ~/.ssh/id_git_sign.pub
```

7. dotfiles の `allowed_signers` を更新する  
現在の署名に追記する
```text
nix/modules/home-manager/git/allowed_signers
```

``` text
<email> namespaces="git" OLD_PUBLIC_KEY
<email> namespaces="git" NEW_PUBLIC_KEY
```

旧署名を残す事で、過去の commit もローカルで検証可能
```text
過去の commit
└─ OLD key → ローカルで検証可能

移行後の commit
└─ NEW key → ローカルで検証可能
```

8. dotfiles に変更を追加して Nix を反映する
``` sh
git add nix/modules/home-manager/git/allowed_signers
```
``` sh
just check
just check-build
just switch
```

反映後、設定内容の確認
``` sh
git config --global --get user.signingKey
git config --global --get gpg.format
git config --global --get gpg.ssh.program
git config --global --get commit.gpgSign
git config --global --get tag.gpgSign
git config --global --get gpg.ssh.allowedSignersFile
```
