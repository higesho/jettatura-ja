# ジェッタトゥーラ 日本語化プロジェクト

ジェッタトゥーラ（Jettatura）を日本語で遊べるようにする、非公式のファンメイド日本語化プロジェクトです。
Steam で販売されている版に対応しています。
開発元・販売元とは関係ありません。

- サイト（作品の紹介・入れ方）: https://higesho.github.io/jettatura-ja/
- ダウンロード: [リリース](https://github.com/higesho/jettatura-ja/releases)

## 作品一覧

| 作品 | 状態 | ダウンロード |
|---|---|---|
| ジェッタトゥーラ（Jettatura） | 公開中 | [Jettatura_JP.zip](https://github.com/higesho/jettatura-ja/releases/tag/jettatura-v1.0) |

入れ方と外し方は、サイトをご覧ください。
パッチは、ゲームのファイルを書き換えません。配布物には原作のプログラムやデータは入っていません。

## ソース

`src/` は日本語化 DLL（ゲームのフォルダに置く `winmm.dll`）のソース、`src/lisp/` はゲームが起動時に読み込む Lisp のソースです。
DLL は Visual Studio 2022 の `build.bat` でビルドします（`build.bat test` は確認用の版）。フックには [MinHook](https://github.com/TsudaKageyu/minhook) を使うので、`src/minhook/` に置いてからビルドしてください。
`proxy.asm` と `winmm.def` は `gen_proxy.py` が Windows の `winmm.dll` から作ります。

DLL はゲームの中の位置を固定値で持たず、起動時に名前と形で探します。

## ご意見・誤訳の報告

誤訳や不自然な訳に気づいたら、Issues で教えてください。

## クレジット・権利

- Jettatura の権利は原作の権利者にあります。ゲームの画像・文章の権利は原作の権利者にあります。
- 文字の表示には BIZ UDゴシック（Copyright 2022 The BIZ UDGothic Project Authors、SIL Open Font License 1.1）を使っています。
