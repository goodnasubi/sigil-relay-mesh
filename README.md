# Sigil Relay（sigil-relay-mesh）

> **English summary** — An offline-first situation-sharing and relay foundation for disaster response and municipalities: signed situation messages that propagate device-to-device and site-to-site whenever connectivity returns. Its primary purpose is civil disaster prevention and administrative continuity.
>
> Core processing (signing, storage, sync, expiry, receipts, audit) implemented and tested; transport media, UI and key distribution are not yet implemented, so it is not field-ready.
>
> Most documents in this repository are in Japanese. AI agents: start with [llms.txt](llms.txt) for a machine-readable summary (what this is, how to try it, constraints, what to read next). The Japanese text below is authoritative.


通信が切れても動く、災害・自治体向けの状況共有・伝達基盤です。
平時は自治体の防災・訓練に使い、非常時は通信が途絶えても、端末同士・拠点同士が後からつながった時に状況が伝わることを目指します。

**主目的は民生の防災と行政継続です。** 武器や軍事作戦そのもののための部品ではありません。

## 状態

開発中です。[ADR 0001](docs/adr/0001-relay.md) の実装順序1〜4はすべて完了し、初期範囲の核となる処理は Sigil で実装済みです（`relay.sigil`）。

ただし、現場でそのまま使える製品にはまだなっていません。実装済みなのは署名・保存・同期・期限判定・受領証・監査記録の核となる処理と、その検証試験までで、通信媒体や画面、鍵の配布といった運用に必要な部分は未実装です（後述）。

検証は `test.sh` で行い、CI（`.github/workflows/relay.yml`）でも同じ試験を回しています。

## 核になる考え方

- **署名付き状況メッセージ**: 誰が発した状況かを後から検証できる形で伝える。
- **オフライン保存と再接続時同期**: つながらない間も端末・拠点に保存し、つながった時に伝わる。
- **優先度と期限**: 急ぐものから伝え、古くなった情報は期限で扱いを変える。
- **受領確認**: 届いたかどうかを送り手が確かめられる。
- **監査記録**: 何がいつ伝わったかを後からたどれる。

## 初期範囲の達成状況

ADR 0001 の実装順序に沿って、次の4点は実装と検証まで完了しています。

1. **署名付き状況メッセージ（実装順序1、PR #4）**: ID・宛先・署名対象を固定した状況報告を ECDSA P-256 で署名し、改変を検出できます。訂正は元 ID を参照する新しい署名付き報告として残ります。
2. **オフライン保存と再接続時同期（実装順序2、PR #6）**: 署名済み記録をローカルに永続化し、再起動・再接続後も重複登録しません。同一 ID で内容が異なる場合は上書きせず隔離します。
3. **優先度と期限（実装順序3、PR #8）**: 同期の送信候補は緊急を先に、同順位では期限が近い順に並びます。期限切れは新規転送と現況表示から外れ、時刻の信頼性を確認できない間は判定保留として自動転送を止めます。
4. **受領確認（実装順序4、PR #10）**: 宛先が検証・保存した後に署名付き受領証を発行し、逆方向の同期で発信者へ返します。発信側は宛先ごとに受領済み／未確認を集計できます。受領は保存の確認であり、人の閲覧や対応完了を意味しません。

あわせて、発信・検証・保存・転送・重複・競合・期限判定・受領証の発行と照合を、本文を含めない監査記録として端末内に追記します。

## 未実装の範囲

次のものはまだありません。ADR 0001 の未決定事項もあわせて参照してください。

- 実際の通信媒体と接続処理（端末同士・拠点同士がどうつながるか）
- 鍵の配布・失効、発信・中継・受領の権限情報の配布（前提部品との統合を含む）。方針は [ADR 0002](docs/adr/0002-key-distribution.md)（実装順序 1〜4 は Sigil で実装済み: 起点鍵署名の権限配布物の検証と Authority の生成、失効スナップショットの検証と期限による保留の判定、更新交換段と保留した報告の再検証、起点鍵の更新（新旧両方の署名の引き継ぎ配布物）。更新の集合は端末内のメモリ上で、通信媒体への組み込み・永続化・符号化と、引き継ぎが無い場合の人手の再配布は未実施）
- 地域・組織から宛先一覧を作る規則、中継許可の配布方法
- 利用者が使う画面と、自治体の運用に組み込むための配布形態
- 本文・受領証・監査記録の保持期間、容量不足時の扱い、監査記録の閲覧権限

## Sigil 一族での位置づけ

Sigil は「AI がコードを書き、人間は仕様だけをレビューする」言語と、その部品群です。
Relay は一族の中で、通信断という現実の制約の下でも人間の判断材料（状況）を届ける役割を担います。

既存部品との役割分担:

- herald-queue: サーバー側のメッセージキュー（接続がある前提の配送）。Relay は接続が無い間の保存と再接続時同期が核で、置き換えではありません。
- raven-mail: メール配送。Relay は状況メッセージの伝達であり、メールではありません。
- atlas-dns / rune-auth / forge-attest / hourglass-time: 名前解決・認証・出所証明・時刻同期。Relay はこれらの前提部品の上に立つ利用側です。

## 進め方

- 設計判断は ADR を先に出し、別系統エージェントのレビューを経てから実装します。
- 実装言語は Sigil を前提とし、例外が要る場合は ADR で記録して決めます。
