# PR 作成規約

## ドラフト

PR は必ずドラフトで作成すること。
`gh pr create` に `--draft` を付与する。
Ready for review への変更はユーザーが行うため、指示がない限り `gh pr ready` を実行しない。

## PR 作成前のレビュー

PR を作成する前に、rules/agents.md の「コードレビュー」に従い `/security-review`・`/code-review`・`/load-review` の3つを通すこと。
rules/code-review.md の「指摘の扱い」で PR 作成前に直すとした指摘が残っている状態で、PR を作成してはならない。

## アサインとレビュワー

PR 作成時は必ず自分をアサインし、GitHub Copilot をレビュワーに設定すること。

- アサイン: `gh pr create` に `--assignee @me` を付与する
- レビュワー: Copilot は `gh` のサブコマンドでは設定できないため、`add-copilot-reviewer.sh` で追加する

```sh
gh pr create --draft --base <base> --assignee @me --title "..." --body "..."
```

`gh pr edit` は引数を省略すると現在のブランチの PR を対象にする。
アサインが漏れた既存 PR に気づいた場合は `gh pr edit <番号> --add-assignee @me` で補うこと。

### Copilot のレビュワー追加

PR を作成したら、必ず以下のスクリプトで Copilot を追加すること。

```sh
~/.claude/scripts/add-copilot-reviewer.sh [<PR番号> | <PR URL> | <ブランチ名>]
```

- 引数を省略すると現在のブランチの PR が対象になる
- 別リポジトリの PR は URL で指定する
- 追加できたかをスクリプト自身が確認し、失敗した場合は終了コード 1 を返す

`gh pr edit --add-reviewer "@copilot"` と REST API の `requested_reviewers` は、成功したように見えるが実際には追加されないため使わないこと。
スクリプトは GraphQL の `requestReviews` を `union: true` 付きで呼び出している（省略すると既存のレビュワーが置き換えられる）。
Bot へのレビュー依頼は `gh pr view --json reviewRequests` には現れないので、確認はスクリプトの出力で行う。

なお Copilot レビュワーは GitHub Enterprise Server では利用できない。

## タイトルと本文

シンプルで分かりやすく、簡潔に書くこと。
読み手が差分を開かなくても変更の概要を把握できる状態を目指す。

- タイトル: 変更内容を1文で表す。
  70文字以内とし、冗長な前置きや装飾を付けない
- 本文: 1項目1行の箇条書きで書き、長文の説明を書かない
- 背景や検討の経緯は関連課題へのリンクに委ね、PR 本文に転記しない

## 本文テンプレート

リポジトリに PR テンプレート（`.github/PULL_REQUEST_TEMPLATE.md` 等）がある場合はそれに従う。
ない場合は以下をデフォルトとして使う。

```md
## 関連課題
- PROJ-123

## 概要
- 変更点を1行ずつ

## 動作確認
- 実行したコマンドと結果

## 補った仕様
- なし

## 注意事項
- なし

🤖 Generated with [Claude Code](https://claude.com/claude-code)
```

各セクションの記載ルール:

- セクションは削除せず、順序も変えない。
  該当がない場合は `- なし` の1行だけ書く（水増しの文章で埋めない）
- 関連課題: GitHub issue は `Closes #123` と書きマージ時に自動クローズさせる。
  Backlog 課題はキーのみ記載する
- 概要: 変更点を1行ずつ書く。
  背景や検討の経緯は関連課題に委ねる
- 動作確認: 実行したテストコマンド・確認手順とその結果を書く。
  未実施の場合はその旨を明記する
- 補った仕様: 要件・課題・ユーザーの指示になく、実装者が仮で決めた業務ルールを、内容と理由の1行ずつで書く（rules/coding.md「要件にない仕様を足さない」）。
  例: `- コンビニの支払期限が当日になるならコンビニ決済を出さない（理由: 支払いが間に合わない恐れ）`
- 注意事項: レビュー時に見てほしい点・既知の制約・マージ順の依存などを書く

リポジトリの PR テンプレートを使う場合も、補った仕様があれば「補った仕様」の節を足して同じように書く。
