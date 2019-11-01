/************************************************************************
 *  オブジェクト: [VAK_日別売上_営業日確定_合算_事前入力考慮]
 *  備考        : [PZ_営業日確定_合算]での日報事前入力データを加味したA_日別売上Fの作成に利用
 *              : 項目の内容は[A_日別売上F]とほぼ同じだが以下の項目は登録に使わないため含まない。
 *              : [売上年度][週CD][曜日区分][休日区分][ユーザID][更新日付]
 *              : また、[WAK_履歴F]の絞り込み条件として以下項目を含む
 *              : [作成日時][SESSIONID]
 *  概要        : ・日報事前入力データ登録区分：2（合算）⇒事前入力データや既存の日報データがあれば有ればその値で合算する
 *              : 　　⇒ISNULL（A_日報事前入力F.[項目名],0) + ISNULL（A_日別売上F.[項目名],0) + WK_AK_日別売上F.総売上
 *              : ・日報事前入力データ登録区分<>2（上書き）⇒事前入力データがあれば事前入力データの値、なければ既存の日報データと営業日確定データを合算する
 *              : 　　⇒ISNULL（A_日報事前入力F.[項目名], ISNULL（A_日別売上F.[項目名],0) + WK_AK_日別売上F.[項目名])
 *  更新履歴    : Rev 18.1.31  No.17_084 売上日報、金種入力対応(s-812) 新規作成 by 吉村み
 *              : Rev 19.7.29  No.18_015 軽減税率対応(s-57) - ⑥売上管理 by 吉村み
 ************************************************************************/

if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VAK_日別売上_営業日確定_合算_事前入力考慮]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VAK_日別売上_営業日確定_合算_事前入力考慮]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

CREATE     VIEW VAK_日別売上_営業日確定_合算_事前入力考慮
AS

SELECT
	WK_AK_日別売上F.作成日時
	, WK_AK_日別売上F.SESSIONID
	, WK_AK_日別売上F.企業CD
	, WK_AK_日別売上F.店舗CD
	, WK_AK_日別売上F.新売上日 AS 売上日
	, ISNULL (A_日報事前入力F.天候               ,0) AS 天候
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.総売上                 ,0) + ISNULL(A_日別売上F.総売上                 ,0) + WK_AK_日別売上F.総売上                  ELSE ISNULL(A_日報事前入力F.総売上                 ,ISNULL(A_日別売上F.総売上                 ,0) +  WK_AK_日別売上F.総売上                 ) END AS 総売上
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.割引件数               ,0) + ISNULL(A_日別売上F.割引件数               ,0) + WK_AK_日別売上F.割引件数                ELSE ISNULL(A_日報事前入力F.割引件数               ,ISNULL(A_日別売上F.割引件数               ,0) +  WK_AK_日別売上F.割引件数               ) END AS 割引件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.割引金額               ,0) + ISNULL(A_日別売上F.割引金額               ,0) + WK_AK_日別売上F.割引金額                ELSE ISNULL(A_日報事前入力F.割引金額               ,ISNULL(A_日別売上F.割引金額               ,0) +  WK_AK_日別売上F.割引金額               ) END AS 割引金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.値引件数               ,0) + ISNULL(A_日別売上F.値引件数               ,0) + WK_AK_日別売上F.値引件数                ELSE ISNULL(A_日報事前入力F.値引件数               ,ISNULL(A_日別売上F.値引件数               ,0) +  WK_AK_日別売上F.値引件数               ) END AS 値引件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.値引金額               ,0) + ISNULL(A_日別売上F.値引金額               ,0) + WK_AK_日別売上F.値引金額                ELSE ISNULL(A_日報事前入力F.値引金額               ,ISNULL(A_日別売上F.値引金額               ,0) +  WK_AK_日別売上F.値引金額               ) END AS 値引金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.販促券件数             ,0) + ISNULL(A_日別売上F.販促券件数             ,0) + WK_AK_日別売上F.販促券件数              ELSE ISNULL(A_日報事前入力F.販促券件数             ,ISNULL(A_日別売上F.販促券件数             ,0) +  WK_AK_日別売上F.販促券件数             ) END AS 販促券件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.販促券金額             ,0) + ISNULL(A_日別売上F.販促券金額             ,0) + WK_AK_日別売上F.販促券金額              ELSE ISNULL(A_日報事前入力F.販促券金額             ,ISNULL(A_日別売上F.販促券金額             ,0) +  WK_AK_日別売上F.販促券金額             ) END AS 販促券金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.ｻｰﾋﾞｽ料                ,0) + ISNULL(A_日別売上F.ｻｰﾋﾞｽ料                ,0) + WK_AK_日別売上F.ｻｰﾋﾞｽ料                 ELSE ISNULL(A_日報事前入力F.ｻｰﾋﾞｽ料                ,ISNULL(A_日別売上F.ｻｰﾋﾞｽ料                ,0) +  WK_AK_日別売上F.ｻｰﾋﾞｽ料                ) END AS ｻｰﾋﾞｽ料
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.純売上                 ,0) + ISNULL(A_日別売上F.純売上                 ,0) + WK_AK_日別売上F.純売上                  ELSE ISNULL(A_日報事前入力F.純売上                 ,ISNULL(A_日別売上F.純売上                 ,0) +  WK_AK_日別売上F.純売上                 ) END AS 純売上
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.外税対象売上           ,0) + ISNULL(A_日別売上F.外税対象売上           ,0) + WK_AK_日別売上F.外税対象売上            ELSE ISNULL(A_日報事前入力F.外税対象売上           ,ISNULL(A_日別売上F.外税対象売上           ,0) +  WK_AK_日別売上F.外税対象売上           ) END AS 外税対象売上
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.内税対象売上           ,0) + ISNULL(A_日別売上F.内税対象売上           ,0) + WK_AK_日別売上F.内税対象売上            ELSE ISNULL(A_日報事前入力F.内税対象売上           ,ISNULL(A_日別売上F.内税対象売上           ,0) +  WK_AK_日別売上F.内税対象売上           ) END AS 内税対象売上
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.非課税対象売上         ,0) + ISNULL(A_日別売上F.非課税対象売上         ,0) + WK_AK_日別売上F.非課税対象売上          ELSE ISNULL(A_日報事前入力F.非課税対象売上         ,ISNULL(A_日別売上F.非課税対象売上         ,0) +  WK_AK_日別売上F.非課税対象売上         ) END AS 非課税対象売上
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.消費税                 ,0) + ISNULL(A_日別売上F.消費税                 ,0) + WK_AK_日別売上F.消費税                  ELSE ISNULL(A_日報事前入力F.消費税                 ,ISNULL(A_日別売上F.消費税                 ,0) +  WK_AK_日別売上F.消費税                 ) END AS 消費税
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.内税消費税             ,0) + ISNULL(A_日別売上F.内税消費税             ,0) + WK_AK_日別売上F.内税消費税              ELSE ISNULL(A_日報事前入力F.内税消費税             ,ISNULL(A_日別売上F.内税消費税             ,0) +  WK_AK_日別売上F.内税消費税             ) END AS 内税消費税
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.組数                   ,0) + ISNULL(A_日別売上F.組数                   ,0) + WK_AK_日別売上F.組数                    ELSE ISNULL(A_日報事前入力F.組数                   ,ISNULL(A_日別売上F.組数                   ,0) +  WK_AK_日別売上F.組数                   ) END AS 組数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.客数                   ,0) + ISNULL(A_日別売上F.客数                   ,0) + WK_AK_日別売上F.客数                    ELSE ISNULL(A_日報事前入力F.客数                   ,ISNULL(A_日別売上F.客数                   ,0) +  WK_AK_日別売上F.客数                   ) END AS 客数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.現金売上件数           ,0) + ISNULL(A_日別売上F.現金売上件数           ,0) + WK_AK_日別売上F.現金売上件数            ELSE ISNULL(A_日報事前入力F.現金売上件数           ,ISNULL(A_日別売上F.現金売上件数           ,0) +  WK_AK_日別売上F.現金売上件数           ) END AS 現金売上件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.現金売上金額           ,0) + ISNULL(A_日別売上F.現金売上金額           ,0) + WK_AK_日別売上F.現金売上金額            ELSE ISNULL(A_日報事前入力F.現金売上金額           ,ISNULL(A_日別売上F.現金売上金額           ,0) +  WK_AK_日別売上F.現金売上金額           ) END AS 現金売上金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.ｸﾚｼﾞｯﾄ売上件数         ,0) + ISNULL(A_日別売上F.ｸﾚｼﾞｯﾄ売上件数         ,0) + WK_AK_日別売上F.ｸﾚｼﾞｯﾄ売上件数          ELSE ISNULL(A_日報事前入力F.ｸﾚｼﾞｯﾄ売上件数         ,ISNULL(A_日別売上F.ｸﾚｼﾞｯﾄ売上件数         ,0) +  WK_AK_日別売上F.ｸﾚｼﾞｯﾄ売上件数         ) END AS ｸﾚｼﾞｯﾄ売上件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.ｸﾚｼﾞｯﾄ売上金額         ,0) + ISNULL(A_日別売上F.ｸﾚｼﾞｯﾄ売上金額         ,0) + WK_AK_日別売上F.ｸﾚｼﾞｯﾄ売上金額          ELSE ISNULL(A_日報事前入力F.ｸﾚｼﾞｯﾄ売上金額         ,ISNULL(A_日別売上F.ｸﾚｼﾞｯﾄ売上金額         ,0) +  WK_AK_日別売上F.ｸﾚｼﾞｯﾄ売上金額         ) END AS ｸﾚｼﾞｯﾄ売上金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金券売上件数           ,0) + ISNULL(A_日別売上F.金券売上件数           ,0) + WK_AK_日別売上F.金券売上件数            ELSE ISNULL(A_日報事前入力F.金券売上件数           ,ISNULL(A_日別売上F.金券売上件数           ,0) +  WK_AK_日別売上F.金券売上件数           ) END AS 金券売上件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金券売上金額           ,0) + ISNULL(A_日別売上F.金券売上金額           ,0) + WK_AK_日別売上F.金券売上金額            ELSE ISNULL(A_日報事前入力F.金券売上金額           ,ISNULL(A_日別売上F.金券売上金額           ,0) +  WK_AK_日別売上F.金券売上金額           ) END AS 金券売上金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.ｸｰﾎﾟﾝ売上釣銭あり件数  ,0) + ISNULL(A_日別売上F.ｸｰﾎﾟﾝ売上釣銭あり件数  ,0) + WK_AK_日別売上F.ｸｰﾎﾟﾝ売上釣銭あり件数   ELSE ISNULL(A_日報事前入力F.ｸｰﾎﾟﾝ売上釣銭あり件数  ,ISNULL(A_日別売上F.ｸｰﾎﾟﾝ売上釣銭あり件数  ,0) +  WK_AK_日別売上F.ｸｰﾎﾟﾝ売上釣銭あり件数  ) END AS ｸｰﾎﾟﾝ売上釣銭あり件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.ｸｰﾎﾟﾝ売上釣銭あり金額  ,0) + ISNULL(A_日別売上F.ｸｰﾎﾟﾝ売上釣銭あり金額  ,0) + WK_AK_日別売上F.ｸｰﾎﾟﾝ売上釣銭あり金額   ELSE ISNULL(A_日報事前入力F.ｸｰﾎﾟﾝ売上釣銭あり金額  ,ISNULL(A_日別売上F.ｸｰﾎﾟﾝ売上釣銭あり金額  ,0) +  WK_AK_日別売上F.ｸｰﾎﾟﾝ売上釣銭あり金額  ) END AS ｸｰﾎﾟﾝ売上釣銭あり金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.ｸｰﾎﾟﾝ売上釣銭なし件数  ,0) + ISNULL(A_日別売上F.ｸｰﾎﾟﾝ売上釣銭なし件数  ,0) + WK_AK_日別売上F.ｸｰﾎﾟﾝ売上釣銭なし件数   ELSE ISNULL(A_日報事前入力F.ｸｰﾎﾟﾝ売上釣銭なし件数  ,ISNULL(A_日別売上F.ｸｰﾎﾟﾝ売上釣銭なし件数  ,0) +  WK_AK_日別売上F.ｸｰﾎﾟﾝ売上釣銭なし件数  ) END AS ｸｰﾎﾟﾝ売上釣銭なし件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.ｸｰﾎﾟﾝ売上釣銭なし金額  ,0) + ISNULL(A_日別売上F.ｸｰﾎﾟﾝ売上釣銭なし金額  ,0) + WK_AK_日別売上F.ｸｰﾎﾟﾝ売上釣銭なし金額   ELSE ISNULL(A_日報事前入力F.ｸｰﾎﾟﾝ売上釣銭なし金額  ,ISNULL(A_日別売上F.ｸｰﾎﾟﾝ売上釣銭なし金額  ,0) +  WK_AK_日別売上F.ｸｰﾎﾟﾝ売上釣銭なし金額  ) END AS ｸｰﾎﾟﾝ売上釣銭なし金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.掛売売上件数           ,0) + ISNULL(A_日別売上F.掛売売上件数           ,0) + WK_AK_日別売上F.掛売売上件数            ELSE ISNULL(A_日報事前入力F.掛売売上件数           ,ISNULL(A_日別売上F.掛売売上件数           ,0) +  WK_AK_日別売上F.掛売売上件数           ) END AS 掛売売上件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.掛売売上金額           ,0) + ISNULL(A_日別売上F.掛売売上金額           ,0) + WK_AK_日別売上F.掛売売上金額            ELSE ISNULL(A_日報事前入力F.掛売売上金額           ,ISNULL(A_日別売上F.掛売売上金額           ,0) +  WK_AK_日別売上F.掛売売上金額           ) END AS 掛売売上金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.端数値引件数           ,0) + ISNULL(A_日別売上F.端数値引件数           ,0) + WK_AK_日別売上F.端数値引件数            ELSE ISNULL(A_日報事前入力F.端数値引件数           ,ISNULL(A_日別売上F.端数値引件数           ,0) +  WK_AK_日別売上F.端数値引件数           ) END AS 端数値引件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.端数値引金額           ,0) + ISNULL(A_日別売上F.端数値引金額           ,0) + WK_AK_日別売上F.端数値引金額            ELSE ISNULL(A_日報事前入力F.端数値引金額           ,ISNULL(A_日別売上F.端数値引金額           ,0) +  WK_AK_日別売上F.端数値引金額           ) END AS 端数値引金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.戻し件数               ,0) + ISNULL(A_日別売上F.戻し件数               ,0) + WK_AK_日別売上F.戻し件数                ELSE ISNULL(A_日報事前入力F.戻し件数               ,ISNULL(A_日別売上F.戻し件数               ,0) +  WK_AK_日別売上F.戻し件数               ) END AS 戻し件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.戻し金額               ,0) + ISNULL(A_日別売上F.戻し金額               ,0) + WK_AK_日別売上F.戻し金額                ELSE ISNULL(A_日報事前入力F.戻し金額               ,ISNULL(A_日別売上F.戻し金額               ,0) +  WK_AK_日別売上F.戻し金額               ) END AS 戻し金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.訂正件数               ,0) + ISNULL(A_日別売上F.訂正件数               ,0) + WK_AK_日別売上F.訂正件数                ELSE ISNULL(A_日報事前入力F.訂正件数               ,ISNULL(A_日別売上F.訂正件数               ,0) +  WK_AK_日別売上F.訂正件数               ) END AS 訂正件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.訂正金額               ,0) + ISNULL(A_日別売上F.訂正金額               ,0) + WK_AK_日別売上F.訂正金額                ELSE ISNULL(A_日報事前入力F.訂正金額               ,ISNULL(A_日別売上F.訂正金額               ,0) +  WK_AK_日別売上F.訂正金額               ) END AS 訂正金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.準備金                 ,0) + ISNULL(A_日別売上F.準備金                 ,0) + WK_AK_日別売上F.準備金                  ELSE ISNULL(A_日報事前入力F.準備金                 ,ISNULL(A_日別売上F.準備金                 ,0) +  WK_AK_日別売上F.準備金                 ) END AS 準備金
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.入金件数               ,0) + ISNULL(A_日別売上F.入金件数               ,0) + WK_AK_日別売上F.入金件数                ELSE ISNULL(A_日報事前入力F.入金件数               ,ISNULL(A_日別売上F.入金件数               ,0) +  WK_AK_日別売上F.入金件数               ) END AS 入金件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.入金金額               ,0) + ISNULL(A_日別売上F.入金金額               ,0) + WK_AK_日別売上F.入金金額                ELSE ISNULL(A_日報事前入力F.入金金額               ,ISNULL(A_日別売上F.入金金額               ,0) +  WK_AK_日別売上F.入金金額               ) END AS 入金金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.出金件数               ,0) + ISNULL(A_日別売上F.出金件数               ,0) + WK_AK_日別売上F.出金件数                ELSE ISNULL(A_日報事前入力F.出金件数               ,ISNULL(A_日別売上F.出金件数               ,0) +  WK_AK_日別売上F.出金件数               ) END AS 出金件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.出金金額               ,0) + ISNULL(A_日別売上F.出金金額               ,0) + WK_AK_日別売上F.出金金額                ELSE ISNULL(A_日報事前入力F.出金金額               ,ISNULL(A_日別売上F.出金金額               ,0) +  WK_AK_日別売上F.出金金額               ) END AS 出金金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.返金件数               ,0) + ISNULL(A_日別売上F.返金件数               ,0) + WK_AK_日別売上F.返金件数                ELSE ISNULL(A_日報事前入力F.返金件数               ,ISNULL(A_日別売上F.返金件数               ,0) +  WK_AK_日別売上F.返金件数               ) END AS 返金件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.返金金額               ,0) + ISNULL(A_日別売上F.返金金額               ,0) + WK_AK_日別売上F.返金金額                ELSE ISNULL(A_日報事前入力F.返金金額               ,ISNULL(A_日別売上F.返金金額               ,0) +  WK_AK_日別売上F.返金金額               ) END AS 返金金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.ﾚｼﾞ残高                ,0) + ISNULL(A_日別売上F.ﾚｼﾞ残高                ,0) + WK_AK_日別売上F.ﾚｼﾞ残高                 ELSE ISNULL(A_日報事前入力F.ﾚｼﾞ残高                ,ISNULL(A_日別売上F.ﾚｼﾞ残高                ,0) +  WK_AK_日別売上F.ﾚｼﾞ残高                ) END AS ﾚｼﾞ残高
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.銀行入金額             ,0) + ISNULL(A_日別売上F.銀行入金額             ,0) + WK_AK_日別売上F.銀行入金額              ELSE ISNULL(A_日報事前入力F.銀行入金額             ,ISNULL(A_日別売上F.銀行入金額             ,0) +  WK_AK_日別売上F.銀行入金額             ) END AS 銀行入金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.釣銭回収額             ,0) + ISNULL(A_日別売上F.釣銭回収額             ,0) + WK_AK_日別売上F.釣銭回収額              ELSE ISNULL(A_日報事前入力F.釣銭回収額             ,ISNULL(A_日別売上F.釣銭回収額             ,0) +  WK_AK_日別売上F.釣銭回収額             ) END AS 釣銭回収額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.過不足                 ,0) + ISNULL(A_日別売上F.過不足                 ,0) + WK_AK_日別売上F.過不足                  ELSE ISNULL(A_日報事前入力F.過不足                 ,ISNULL(A_日別売上F.過不足                 ,0) +  WK_AK_日別売上F.過不足                 ) END AS 過不足
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.仕入準備金             ,0) + ISNULL(A_日別売上F.仕入準備金             ,0) + WK_AK_日別売上F.仕入準備金              ELSE ISNULL(A_日報事前入力F.仕入準備金             ,ISNULL(A_日別売上F.仕入準備金             ,0) +  WK_AK_日別売上F.仕入準備金             ) END AS 仕入準備金
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.仕入金                 ,0) + ISNULL(A_日別売上F.仕入金                 ,0) + WK_AK_日別売上F.仕入金                  ELSE ISNULL(A_日報事前入力F.仕入金                 ,ISNULL(A_日別売上F.仕入金                 ,0) +  WK_AK_日別売上F.仕入金                 ) END AS 仕入金
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.繰越準備金             ,0) + ISNULL(A_日別売上F.繰越準備金             ,0) + WK_AK_日別売上F.繰越準備金              ELSE ISNULL(A_日報事前入力F.繰越準備金             ,ISNULL(A_日別売上F.繰越準備金             ,0) +  WK_AK_日別売上F.繰越準備金             ) END AS 繰越準備金
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.入金後過不足           ,0) + ISNULL(A_日別売上F.入金後過不足           ,0) + WK_AK_日別売上F.入金後過不足            ELSE ISNULL(A_日報事前入力F.入金後過不足           ,ISNULL(A_日別売上F.入金後過不足           ,0) +  WK_AK_日別売上F.入金後過不足           ) END AS 入金後過不足
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種10000              ,0) + ISNULL(A_日別売上F.金種10000              ,0) + WK_AK_日別売上F.金種10000               ELSE ISNULL(A_日報事前入力F.金種10000              ,ISNULL(A_日別売上F.金種10000              ,0) +  WK_AK_日別売上F.金種10000              ) END AS 金種10000
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種5000               ,0) + ISNULL(A_日別売上F.金種5000               ,0) + WK_AK_日別売上F.金種5000                ELSE ISNULL(A_日報事前入力F.金種5000               ,ISNULL(A_日別売上F.金種5000               ,0) +  WK_AK_日別売上F.金種5000               ) END AS 金種5000
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種2000               ,0) + ISNULL(A_日別売上F.金種2000               ,0) + WK_AK_日別売上F.金種2000                ELSE ISNULL(A_日報事前入力F.金種2000               ,ISNULL(A_日別売上F.金種2000               ,0) +  WK_AK_日別売上F.金種2000               ) END AS 金種2000
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種1000               ,0) + ISNULL(A_日別売上F.金種1000               ,0) + WK_AK_日別売上F.金種1000                ELSE ISNULL(A_日報事前入力F.金種1000               ,ISNULL(A_日別売上F.金種1000               ,0) +  WK_AK_日別売上F.金種1000               ) END AS 金種1000
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種500                ,0) + ISNULL(A_日別売上F.金種500                ,0) + WK_AK_日別売上F.金種500                 ELSE ISNULL(A_日報事前入力F.金種500                ,ISNULL(A_日別売上F.金種500                ,0) +  WK_AK_日別売上F.金種500                ) END AS 金種500
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種100                ,0) + ISNULL(A_日別売上F.金種100                ,0) + WK_AK_日別売上F.金種100                 ELSE ISNULL(A_日報事前入力F.金種100                ,ISNULL(A_日別売上F.金種100                ,0) +  WK_AK_日別売上F.金種100                ) END AS 金種100
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種50                 ,0) + ISNULL(A_日別売上F.金種50                 ,0) + WK_AK_日別売上F.金種50                  ELSE ISNULL(A_日報事前入力F.金種50                 ,ISNULL(A_日別売上F.金種50                 ,0) +  WK_AK_日別売上F.金種50                 ) END AS 金種50
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種10                 ,0) + ISNULL(A_日別売上F.金種10                 ,0) + WK_AK_日別売上F.金種10                  ELSE ISNULL(A_日報事前入力F.金種10                 ,ISNULL(A_日別売上F.金種10                 ,0) +  WK_AK_日別売上F.金種10                 ) END AS 金種10
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種5                  ,0) + ISNULL(A_日別売上F.金種5                  ,0) + WK_AK_日別売上F.金種5                   ELSE ISNULL(A_日報事前入力F.金種5                  ,ISNULL(A_日別売上F.金種5                  ,0) +  WK_AK_日別売上F.金種5                  ) END AS 金種5
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種1                  ,0) + ISNULL(A_日別売上F.金種1                  ,0) + WK_AK_日別売上F.金種1                   ELSE ISNULL(A_日報事前入力F.金種1                  ,ISNULL(A_日別売上F.金種1                  ,0) +  WK_AK_日別売上F.金種1                  ) END AS 金種1
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.値割引税               ,0) + ISNULL(A_日別売上F.値割引税               ,0) + WK_AK_日別売上F.値割引税                ELSE ISNULL(A_日報事前入力F.値割引税               ,ISNULL(A_日別売上F.値割引税               ,0) +  WK_AK_日別売上F.値割引税               ) END AS 値割引税
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.外税対象売上_標準税率分,0) + ISNULL(A_日別売上F.外税対象売上_標準税率分,0) + WK_AK_日別売上F.外税対象売上_標準税率分 ELSE ISNULL(A_日報事前入力F.外税対象売上_標準税率分,ISNULL(A_日別売上F.外税対象売上_標準税率分,0) +  WK_AK_日別売上F.外税対象売上_標準税率分) END AS 外税対象売上_標準税率分
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.外税対象売上_軽減税率分,0) + ISNULL(A_日別売上F.外税対象売上_軽減税率分,0) + WK_AK_日別売上F.外税対象売上_軽減税率分 ELSE ISNULL(A_日報事前入力F.外税対象売上_軽減税率分,ISNULL(A_日別売上F.外税対象売上_軽減税率分,0) +  WK_AK_日別売上F.外税対象売上_軽減税率分) END AS 外税対象売上_軽減税率分
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.内税対象売上_標準税率分,0) + ISNULL(A_日別売上F.内税対象売上_標準税率分,0) + WK_AK_日別売上F.内税対象売上_標準税率分 ELSE ISNULL(A_日報事前入力F.内税対象売上_標準税率分,ISNULL(A_日別売上F.内税対象売上_標準税率分,0) +  WK_AK_日別売上F.内税対象売上_標準税率分) END AS 内税対象売上_標準税率分
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.内税対象売上_軽減税率分,0) + ISNULL(A_日別売上F.内税対象売上_軽減税率分,0) + WK_AK_日別売上F.内税対象売上_軽減税率分 ELSE ISNULL(A_日報事前入力F.内税対象売上_軽減税率分,ISNULL(A_日別売上F.内税対象売上_軽減税率分,0) +  WK_AK_日別売上F.内税対象売上_軽減税率分) END AS 内税対象売上_軽減税率分
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.消費税_標準税率分      ,0) + ISNULL(A_日別売上F.消費税_標準税率分      ,0) + WK_AK_日別売上F.消費税_標準税率分       ELSE ISNULL(A_日報事前入力F.消費税_標準税率分      ,ISNULL(A_日別売上F.消費税_標準税率分      ,0) +  WK_AK_日別売上F.消費税_標準税率分      ) END AS 消費税_標準税率分
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.消費税_軽減税率分      ,0) + ISNULL(A_日別売上F.消費税_軽減税率分      ,0) + WK_AK_日別売上F.消費税_軽減税率分       ELSE ISNULL(A_日報事前入力F.消費税_軽減税率分      ,ISNULL(A_日別売上F.消費税_軽減税率分      ,0) +  WK_AK_日別売上F.消費税_軽減税率分      ) END AS 消費税_軽減税率分
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.内税消費税_標準税率分  ,0) + ISNULL(A_日別売上F.内税消費税_標準税率分  ,0) + WK_AK_日別売上F.内税消費税_標準税率分   ELSE ISNULL(A_日報事前入力F.内税消費税_標準税率分  ,ISNULL(A_日別売上F.内税消費税_標準税率分  ,0) +  WK_AK_日別売上F.内税消費税_標準税率分  ) END AS 内税消費税_標準税率分
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.内税消費税_軽減税率分  ,0) + ISNULL(A_日別売上F.内税消費税_軽減税率分  ,0) + WK_AK_日別売上F.内税消費税_軽減税率分   ELSE ISNULL(A_日報事前入力F.内税消費税_軽減税率分  ,ISNULL(A_日別売上F.内税消費税_軽減税率分  ,0) +  WK_AK_日別売上F.内税消費税_軽減税率分  ) END AS 内税消費税_軽減税率分
    FROM ( 
        SELECT
		    WAK_履歴F.作成日時
		  , WAK_履歴F.SESSIONID
          , AK_日別売上F.企業CD
          , AK_日別売上F.店舗CD
          , WAK_履歴F.新売上日
          , SUM(AK_日別売上F.総売上) AS 総売上
          , SUM(割引件数) AS 割引件数
          , SUM(割引金額) AS 割引金額
          , SUM(値引件数) AS 値引件数
          , SUM(値引金額) AS 値引金額
          , SUM(販促券件数) AS 販促券件数
          , SUM(販促券金額) AS 販促券金額
          , SUM(ｻｰﾋﾞｽ料) AS ｻｰﾋﾞｽ料
          , SUM(AK_日別売上F.純売上) AS 純売上
          , SUM(外税対象売上) AS 外税対象売上
          , SUM(内税対象売上) AS 内税対象売上
          , SUM(非課税対象売上) AS 非課税対象売上
          , SUM(消費税) AS 消費税
          , SUM(内税消費税) AS 内税消費税
          , SUM(組数) AS 組数
          , SUM(客数) AS 客数
          , SUM(現金売上件数) AS 現金売上件数
          , SUM(現金売上金額) AS 現金売上金額
          , SUM(ｸﾚｼﾞｯﾄ売上件数) AS ｸﾚｼﾞｯﾄ売上件数
          , SUM(ｸﾚｼﾞｯﾄ売上金額) AS ｸﾚｼﾞｯﾄ売上金額
          , SUM(金券売上件数) AS 金券売上件数
          , SUM(金券売上金額) AS 金券売上金額
          , SUM(ｸｰﾎﾟﾝ売上釣銭あり件数) AS ｸｰﾎﾟﾝ売上釣銭あり件数
          , SUM(ｸｰﾎﾟﾝ売上釣銭あり金額) AS ｸｰﾎﾟﾝ売上釣銭あり金額
          , SUM(ｸｰﾎﾟﾝ売上釣銭なし件数) AS ｸｰﾎﾟﾝ売上釣銭なし件数
          , SUM(ｸｰﾎﾟﾝ売上釣銭なし金額) AS ｸｰﾎﾟﾝ売上釣銭なし金額
          , SUM(掛売売上件数) AS 掛売売上件数
          , SUM(掛売売上金額) AS 掛売売上金額
          , SUM(端数値引件数) AS 端数値引件数
          , SUM(端数値引金額) AS 端数値引金額
          , SUM(戻し件数) AS 戻し件数
          , SUM(戻し金額) AS 戻し金額
          , SUM(訂正件数) AS 訂正件数
          , SUM(訂正金額) AS 訂正金額
          , SUM(準備金) AS 準備金
          , SUM(入金件数) AS 入金件数
          , SUM(入金金額) AS 入金金額
          , SUM(出金件数) AS 出金件数
          , SUM(出金金額) AS 出金金額
          , SUM(返金件数) AS 返金件数
          , SUM(返金金額) AS 返金金額
          , SUM(ﾚｼﾞ残高) AS ﾚｼﾞ残高
          , SUM(銀行入金額) AS 銀行入金額
          , SUM(釣銭回収額) AS 釣銭回収額
          , SUM(過不足) AS 過不足
          , SUM(仕入準備金) AS 仕入準備金
          , SUM(仕入金) AS 仕入金
          , SUM(繰越準備金) AS 繰越準備金
          , SUM(入金後過不足) AS 入金後過不足
          , SUM(金種10000) AS 金種10000
          , SUM(金種5000) AS 金種5000
          , SUM(金種2000) AS 金種2000
          , SUM(金種1000) AS 金種1000
          , SUM(金種500) AS 金種500
          , SUM(金種100) AS 金種100
          , SUM(金種50) AS 金種50
          , SUM(金種10) AS 金種10
          , SUM(金種5) AS 金種5
          , SUM(金種1) AS 金種1
          , SUM(値割引税) AS 値割引税 
		  , SUM(外税対象売上_標準税率分) AS 外税対象売上_標準税率分
		  , SUM(外税対象売上_軽減税率分) AS 外税対象売上_軽減税率分
		  , SUM(内税対象売上_標準税率分) AS 内税対象売上_標準税率分
		  , SUM(内税対象売上_軽減税率分) AS 内税対象売上_軽減税率分
		  , SUM(消費税_標準税率分) AS 消費税_標準税率分
		  , SUM(消費税_軽減税率分) AS 消費税_軽減税率分
		  , SUM(内税消費税_標準税率分) AS 内税消費税_標準税率分
		  , SUM(内税消費税_軽減税率分) AS 内税消費税_軽減税率分
        FROM AK_日別売上F 
          INNER JOIN WAK_履歴F 
            ON WAK_履歴F.企業CD = AK_日別売上F.企業CD 
            AND WAK_履歴F.店舗CD = AK_日別売上F.店舗CD 
            AND WAK_履歴F.旧売上日 = AK_日別売上F.売上日 
			AND WAK_履歴F.処理ﾌﾗｸﾞ = 1 --※合算処理での呼び出し用のため処理ﾌﾗｸﾞ=1のデータで絞り込む
        GROUP BY
		    WAK_履歴F.作成日時
		  , WAK_履歴F.SESSIONID
		  , WAK_履歴F.処理ﾌﾗｸﾞ
          , AK_日別売上F.企業CD
          , AK_日別売上F.店舗CD
          , WAK_履歴F.新売上日
      ) AS WK_AK_日別売上F --※新売上日単位で合算したデータ
      INNER JOIN M_企業修正 
        ON M_企業修正.企業CD = WK_AK_日別売上F.企業CD 
      LEFT JOIN A_日別売上F 
        ON A_日別売上F.企業CD = WK_AK_日別売上F.企業CD 
        AND A_日別売上F.店舗CD = WK_AK_日別売上F.店舗CD 
        AND A_日別売上F.売上日 = WK_AK_日別売上F.新売上日 
      LEFT JOIN A_日報事前入力F --※事前入力データは処理が必要なもののみ取得されるように絞り込んでおく
        ON A_日報事前入力F.企業CD = WK_AK_日別売上F.企業CD 
        AND A_日報事前入力F.店舗CD = WK_AK_日別売上F.店舗CD 
        AND A_日報事前入力F.売上日 = WK_AK_日別売上F.新売上日
		AND (M_企業修正.日報事前入力データ登録区分 = 1 OR A_日報事前入力F.合算済み区分 = 0)


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO