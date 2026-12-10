# Oracle APEXlang ハンズオン｜申請ポータル

申請ポータルの見出しを「申請一覧」から「申請一覧（演習）」に変えます。同じURLで新しい見出しとデモデータ4件を表示し、GitHubのPRでその1行を確認できれば完了です。

**初回版を開く → 見出しを変える → 同じアプリに反映する → PRで確認する**

- **準備済み・実習の続き** → [1. 初回版を開く](#1-初回版を開く)
- **初めて準備する** → [準備担当者向けの手順](apexlang-portal-setup.md#prepare)
- **接続せずに試す** → [PCだけで見出しの変更を試す](#pcだけで見出しの変更を試す)

## 1. 初回版を開く

**開く画面**　ブラウザーと、演習用のクローンを開いたClaude CodeまたはCodex。

1. 案内された実行URLを開き、実行用APEXユーザーでサインインします。アプリID・別名と実行URLを控えます。
2. `application.apx` が直下にある演習用クローンを開きます。次の指示をAIに貼ります。

```text
このフォルダが演習用のGitルートか確認してください。application.apx、
現在のブランチ、git status --short、originのプッシュ先を表示してください。
各結果を私に見せて、ファイルやGitの設定を変更せずに待ってください。
```

**成功の目印**　「申請一覧」と北支店・西支店の各2件が表示される。クローンは準備済みの演習用Privateリポジトリを指し、`main` にいて作業中の変更がない。

**止まったら**　[初回版が見えない場合](apexlang-portal-setup.md#runtime)・[Gitの確認](apexlang-portal-setup.md#git-setup)。

## 2. 見出しを1行変える

**開く画面**　手順1で確認したクローンのClaude CodeまたはCodex。

**操作**　次の指示を貼り、表示された差分を確認します。

```text
確認済みの演習用クローンで、mainから作業ブランチ workshop/request-list-title を作ってください。
同名のブランチがある場合は、状態と差分を見せて待ってください。
pages/p00001-home.apx の requests リージョンの title だけを
「申請一覧」から「申請一覧（演習）」へ変えてください。
git diff を見せて止めてください。コミットやプッシュはまだ不要です。
```

**成功の目印**　`pages/p00001-home.apx` の `region requests` 内の `title` だけが変わっている。

**止まったら**　[Gitの確認](apexlang-portal-setup.md#git-setup)へ。すでに作業ブランチがあれば、演習用リポジトリと差分を確認してから続けます。

## 3. 同じアプリに反映する

**開く画面**　自分で入力できるSQLclのタブと、手順1のブラウザーのタブ。

1. [接続先を照合](apexlang-portal-setup.md#sqlcl-check)し、同じSQLclを開いたままにします。
2. 値を置き換えて定義を検査します。

   ```sql
   apex validate -input "クローンのフルパス" -workspace ワークスペース名
   ```

   `Validation successful.` が出たら、初回と同じワークスペース、解析スキーマ、アプリID、別名を確認して取り込みます。

   ```sql
   apex import -input "クローンのフルパス" -workspace ワークスペース名 -schema 解析スキーマ名 -id アプリID -alias 別名
   ```

3. `Import successful.` と対象IDを確認し、手順1の実行URLを再読み込みします。

**成功の目印**　同じURLに「申請一覧（演習）」とデモデータ4件が表示される。

**止まったら**　接続先の不一致、検査や取り込みのエラーが出たら操作を止め、[症状別の確認](apexlang-portal-setup.md#troubleshooting)へ進みます。

## 4. PRで1行を確認する

**開く画面**　同じクローンと、ブラウザーの演習用Privateリポジトリ。

1. 次のコマンドで、送信先・ブランチ・変更ファイルを確認します。演習用のPrivateリポジトリを指し、作業ブランチにいて、変更が対象ファイルだけの場合に進みます。

   ```bash
   git remote get-url --push origin
   git branch --show-current
   git status --short
   ```

   対象ファイルをステージし、`git diff --cached` が見出し1行の変更であることを確認してからコミットします。

   ```bash
   git add -- pages/p00001-home.apx
   git diff --cached
   ```

   差分の確認後にコミットし、`main` と比較します。

   ```bash
   git commit -m "Change request list heading"
   git diff main...HEAD
   ```

   `main` との差分が見出し1行なら、作業ブランチを送信します。

   ```bash
   git push -u origin workshop/request-list-title
   ```

2. GitHubで **Pull requests → New pull request** を開きます。同じ演習用リポジトリで **base** を `main`、**compare** を作業ブランチにします。比較画面を確認して **Create pull request** を押します。

**成功の目印**　**Files changed** に見出し1行の変更が表示される。実習は差分の確認までです。

**止まったら**　[Gitの確認](apexlang-portal-setup.md#git-setup)へ。プッシュやPRができない場合は、手元の差分を確認し、PRを再開する位置を控えます。

<a id="補足練習用ファイルの申請一覧を書き換える"></a>

## PCだけで見出しの変更を試す

[演習キット（ZIP）](downloads/apexlang-portal-kit.zip)を開き、**Download raw file** でダウンロードして展開します。`application.apx` が直下にある `app` をClaude CodeまたはCodexで開き、次を貼ります。

```text
pages/p00001-home.apx の requests リージョンの title を
「申請一覧」から「申請一覧（演習）」へ変えて、変更前後の1行を表示してください。
DB接続やGitHubへの送信は不要です。
```

**成功の目印**　変更前後の1行が表示される。次に初回配置から始める場合は、ZIPを別の場所に展開してください。
