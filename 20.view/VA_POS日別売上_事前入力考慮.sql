/************************************************************************
 *  オブジェクト: [VA_POS日別売上_事前入力考慮]
 *  備考        : [PA_POS集信ﾃﾞｰﾀ更新]で日報事前入力データを加味したA_日別売上Fの作成に利用
 *  更新履歴    : Rev 18.1.17  No.17_084 売上日報、金種入力対応(s-812) 新規作成 by 吉村み
 *              : Rev 19.7.24  No.18_015 軽減税率対応(s-57) - ⑥売上管理 by 吉村み
 ************************************************************************/

if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[VA_POS日別売上_事前入力考慮]') and OBJECTPROPERTY(id, N'IsView') = 1)
drop view [dbo].[VA_POS日別売上_事前入力考慮]
GO

SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

CREATE     VIEW VA_POS日別売上_事前入力考慮

AS

SELECT
	WA_POS日別売上F.企業CD
	, WA_POS日別売上F.店舗CD
	, WA_POS日別売上F.売上日
	, WA_POS日別売上F.売上年度
	, WA_POS日別売上F.週CD
	, WA_POS日別売上F.曜日区分
	, WA_POS日別売上F.休日区分
	, CASE WHEN ISNULL(A_日報事前入力F.天候,0) <> 0 THEN A_日報事前入力F.天候 ELSE WA_POS日別売上F.天候 END AS 天候
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.総売上                 ,0) + WA_POS日別売上F.総売上                  ELSE ISNULL(A_日報事前入力F.総売上                  ,WA_POS日別売上F.総売上                 ) END AS 総売上
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.割引件数               ,0) + WA_POS日別売上F.割引件数                ELSE ISNULL(A_日報事前入力F.割引件数                ,WA_POS日別売上F.割引件数               ) END AS 割引件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.割引金額               ,0) + WA_POS日別売上F.割引金額                ELSE ISNULL(A_日報事前入力F.割引金額                ,WA_POS日別売上F.割引金額               ) END AS 割引金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.値引件数               ,0) + WA_POS日別売上F.値引件数                ELSE ISNULL(A_日報事前入力F.値引件数                ,WA_POS日別売上F.値引件数               ) END AS 値引件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.値引金額               ,0) + WA_POS日別売上F.値引金額                ELSE ISNULL(A_日報事前入力F.値引金額                ,WA_POS日別売上F.値引金額               ) END AS 値引金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.販促券件数             ,0) + WA_POS日別売上F.販促券件数              ELSE ISNULL(A_日報事前入力F.販促券件数              ,WA_POS日別売上F.販促券件数             ) END AS 販促券件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.販促券金額             ,0) + WA_POS日別売上F.販促券金額              ELSE ISNULL(A_日報事前入力F.販促券金額              ,WA_POS日別売上F.販促券金額             ) END AS 販促券金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.ｻｰﾋﾞｽ料                ,0) + WA_POS日別売上F.ｻｰﾋﾞｽ料                 ELSE ISNULL(A_日報事前入力F.ｻｰﾋﾞｽ料                 ,WA_POS日別売上F.ｻｰﾋﾞｽ料                ) END AS ｻｰﾋﾞｽ料
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.純売上                 ,0) + WA_POS日別売上F.純売上                  ELSE ISNULL(A_日報事前入力F.純売上                  ,WA_POS日別売上F.純売上                 ) END AS 純売上
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.外税対象売上           ,0) + WA_POS日別売上F.外税対象売上            ELSE ISNULL(A_日報事前入力F.外税対象売上            ,WA_POS日別売上F.外税対象売上           ) END AS 外税対象売上
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.内税対象売上           ,0) + WA_POS日別売上F.内税対象売上            ELSE ISNULL(A_日報事前入力F.内税対象売上            ,WA_POS日別売上F.内税対象売上           ) END AS 内税対象売上
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.非課税対象売上         ,0) + WA_POS日別売上F.非課税対象売上          ELSE ISNULL(A_日報事前入力F.非課税対象売上          ,WA_POS日別売上F.非課税対象売上         ) END AS 非課税対象売上
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.消費税                 ,0) + WA_POS日別売上F.消費税                  ELSE ISNULL(A_日報事前入力F.消費税                  ,WA_POS日別売上F.消費税                 ) END AS 消費税
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.内税消費税             ,0) + WA_POS日別売上F.内税消費税              ELSE ISNULL(A_日報事前入力F.内税消費税              ,WA_POS日別売上F.内税消費税             ) END AS 内税消費税
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.組数                   ,0) + WA_POS日別売上F.組数                    ELSE ISNULL(A_日報事前入力F.組数                    ,WA_POS日別売上F.組数                   ) END AS 組数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.客数                   ,0) + WA_POS日別売上F.客数                    ELSE ISNULL(A_日報事前入力F.客数                    ,WA_POS日別売上F.客数                   ) END AS 客数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.現金売上件数           ,0) + WA_POS日別売上F.現金売上件数            ELSE ISNULL(A_日報事前入力F.現金売上件数            ,WA_POS日別売上F.現金売上件数           ) END AS 現金売上件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.現金売上金額           ,0) + WA_POS日別売上F.現金売上金額            ELSE ISNULL(A_日報事前入力F.現金売上金額            ,WA_POS日別売上F.現金売上金額           ) END AS 現金売上金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.ｸﾚｼﾞｯﾄ売上件数         ,0) + WA_POS日別売上F.ｸﾚｼﾞｯﾄ売上件数          ELSE ISNULL(A_日報事前入力F.ｸﾚｼﾞｯﾄ売上件数          ,WA_POS日別売上F.ｸﾚｼﾞｯﾄ売上件数         ) END AS ｸﾚｼﾞｯﾄ売上件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.ｸﾚｼﾞｯﾄ売上金額         ,0) + WA_POS日別売上F.ｸﾚｼﾞｯﾄ売上金額          ELSE ISNULL(A_日報事前入力F.ｸﾚｼﾞｯﾄ売上金額          ,WA_POS日別売上F.ｸﾚｼﾞｯﾄ売上金額         ) END AS ｸﾚｼﾞｯﾄ売上金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金券売上件数           ,0) + WA_POS日別売上F.金券売上件数            ELSE ISNULL(A_日報事前入力F.金券売上件数            ,WA_POS日別売上F.金券売上件数           ) END AS 金券売上件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金券売上金額           ,0) + WA_POS日別売上F.金券売上金額            ELSE ISNULL(A_日報事前入力F.金券売上金額            ,WA_POS日別売上F.金券売上金額           ) END AS 金券売上金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.ｸｰﾎﾟﾝ売上釣銭あり件数  ,0) + WA_POS日別売上F.ｸｰﾎﾟﾝ売上釣銭あり件数   ELSE ISNULL(A_日報事前入力F.ｸｰﾎﾟﾝ売上釣銭あり件数   ,WA_POS日別売上F.ｸｰﾎﾟﾝ売上釣銭あり件数  ) END AS ｸｰﾎﾟﾝ売上釣銭あり件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.ｸｰﾎﾟﾝ売上釣銭あり金額  ,0) + WA_POS日別売上F.ｸｰﾎﾟﾝ売上釣銭あり金額   ELSE ISNULL(A_日報事前入力F.ｸｰﾎﾟﾝ売上釣銭あり金額   ,WA_POS日別売上F.ｸｰﾎﾟﾝ売上釣銭あり金額  ) END AS ｸｰﾎﾟﾝ売上釣銭あり金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.ｸｰﾎﾟﾝ売上釣銭なし件数  ,0) + WA_POS日別売上F.ｸｰﾎﾟﾝ売上釣銭なし件数   ELSE ISNULL(A_日報事前入力F.ｸｰﾎﾟﾝ売上釣銭なし件数   ,WA_POS日別売上F.ｸｰﾎﾟﾝ売上釣銭なし件数  ) END AS ｸｰﾎﾟﾝ売上釣銭なし件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.ｸｰﾎﾟﾝ売上釣銭なし金額  ,0) + WA_POS日別売上F.ｸｰﾎﾟﾝ売上釣銭なし金額   ELSE ISNULL(A_日報事前入力F.ｸｰﾎﾟﾝ売上釣銭なし金額   ,WA_POS日別売上F.ｸｰﾎﾟﾝ売上釣銭なし金額  ) END AS ｸｰﾎﾟﾝ売上釣銭なし金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.掛売売上件数           ,0) + WA_POS日別売上F.掛売売上件数            ELSE ISNULL(A_日報事前入力F.掛売売上件数            ,WA_POS日別売上F.掛売売上件数           ) END AS 掛売売上件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.掛売売上金額           ,0) + WA_POS日別売上F.掛売売上金額            ELSE ISNULL(A_日報事前入力F.掛売売上金額            ,WA_POS日別売上F.掛売売上金額           ) END AS 掛売売上金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.端数値引件数           ,0) + WA_POS日別売上F.端数値引件数            ELSE ISNULL(A_日報事前入力F.端数値引件数            ,WA_POS日別売上F.端数値引件数           ) END AS 端数値引件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.端数値引金額           ,0) + WA_POS日別売上F.端数値引金額            ELSE ISNULL(A_日報事前入力F.端数値引金額            ,WA_POS日別売上F.端数値引金額           ) END AS 端数値引金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.戻し件数               ,0) + WA_POS日別売上F.戻し件数                ELSE ISNULL(A_日報事前入力F.戻し件数                ,WA_POS日別売上F.戻し件数               ) END AS 戻し件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.戻し金額               ,0) + WA_POS日別売上F.戻し金額                ELSE ISNULL(A_日報事前入力F.戻し金額                ,WA_POS日別売上F.戻し金額               ) END AS 戻し金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.訂正件数               ,0) + WA_POS日別売上F.訂正件数                ELSE ISNULL(A_日報事前入力F.訂正件数                ,WA_POS日別売上F.訂正件数               ) END AS 訂正件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.訂正金額               ,0) + WA_POS日別売上F.訂正金額                ELSE ISNULL(A_日報事前入力F.訂正金額                ,WA_POS日別売上F.訂正金額               ) END AS 訂正金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.準備金                 ,0) + WA_POS日別売上F.準備金                  ELSE ISNULL(A_日報事前入力F.準備金                  ,WA_POS日別売上F.準備金                 ) END AS 準備金
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.入金件数               ,0) + WA_POS日別売上F.入金件数                ELSE ISNULL(A_日報事前入力F.入金件数                ,WA_POS日別売上F.入金件数               ) END AS 入金件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.入金金額               ,0) + WA_POS日別売上F.入金金額                ELSE ISNULL(A_日報事前入力F.入金金額                ,WA_POS日別売上F.入金金額               ) END AS 入金金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.出金件数               ,0) + WA_POS日別売上F.出金件数                ELSE ISNULL(A_日報事前入力F.出金件数                ,WA_POS日別売上F.出金件数               ) END AS 出金件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.出金金額               ,0) + WA_POS日別売上F.出金金額                ELSE ISNULL(A_日報事前入力F.出金金額                ,WA_POS日別売上F.出金金額               ) END AS 出金金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.返金件数               ,0) + WA_POS日別売上F.返金件数                ELSE ISNULL(A_日報事前入力F.返金件数                ,WA_POS日別売上F.返金件数               ) END AS 返金件数
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.返金金額               ,0) + WA_POS日別売上F.返金金額                ELSE ISNULL(A_日報事前入力F.返金金額                ,WA_POS日別売上F.返金金額               ) END AS 返金金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.ﾚｼﾞ残高                ,0) + WA_POS日別売上F.ﾚｼﾞ残高                 ELSE ISNULL(A_日報事前入力F.ﾚｼﾞ残高                 ,WA_POS日別売上F.ﾚｼﾞ残高                ) END AS ﾚｼﾞ残高
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.銀行入金額             ,0) + WA_POS日別売上F.銀行入金額              ELSE ISNULL(A_日報事前入力F.銀行入金額              ,WA_POS日別売上F.銀行入金額             ) END AS 銀行入金額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.釣銭回収額             ,0) + WA_POS日別売上F.釣銭回収額              ELSE ISNULL(A_日報事前入力F.釣銭回収額              ,WA_POS日別売上F.釣銭回収額             ) END AS 釣銭回収額
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.過不足                 ,0) + WA_POS日別売上F.過不足                  ELSE ISNULL(A_日報事前入力F.過不足                  ,WA_POS日別売上F.過不足                 ) END AS 過不足
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.仕入準備金             ,0) + WA_POS日別売上F.仕入準備金              ELSE ISNULL(A_日報事前入力F.仕入準備金              ,WA_POS日別売上F.仕入準備金             ) END AS 仕入準備金
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.仕入金                 ,0) + WA_POS日別売上F.仕入金                  ELSE ISNULL(A_日報事前入力F.仕入金                  ,WA_POS日別売上F.仕入金                 ) END AS 仕入金
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.繰越準備金             ,0) + WA_POS日別売上F.繰越準備金              ELSE ISNULL(A_日報事前入力F.繰越準備金              ,WA_POS日別売上F.繰越準備金             ) END AS 繰越準備金
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.入金後過不足           ,0) + WA_POS日別売上F.入金後過不足            ELSE ISNULL(A_日報事前入力F.入金後過不足            ,WA_POS日別売上F.入金後過不足           ) END AS 入金後過不足
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種10000              ,0) + WA_POS日別売上F.金種10000               ELSE ISNULL(A_日報事前入力F.金種10000               ,WA_POS日別売上F.金種10000              ) END AS 金種10000
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種5000               ,0) + WA_POS日別売上F.金種5000                ELSE ISNULL(A_日報事前入力F.金種5000                ,WA_POS日別売上F.金種5000               ) END AS 金種5000
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種2000               ,0) + WA_POS日別売上F.金種2000                ELSE ISNULL(A_日報事前入力F.金種2000                ,WA_POS日別売上F.金種2000               ) END AS 金種2000
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種1000               ,0) + WA_POS日別売上F.金種1000                ELSE ISNULL(A_日報事前入力F.金種1000                ,WA_POS日別売上F.金種1000               ) END AS 金種1000
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種500                ,0) + WA_POS日別売上F.金種500                 ELSE ISNULL(A_日報事前入力F.金種500                 ,WA_POS日別売上F.金種500                ) END AS 金種500
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種100                ,0) + WA_POS日別売上F.金種100                 ELSE ISNULL(A_日報事前入力F.金種100                 ,WA_POS日別売上F.金種100                ) END AS 金種100
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種50                 ,0) + WA_POS日別売上F.金種50                  ELSE ISNULL(A_日報事前入力F.金種50                  ,WA_POS日別売上F.金種50                 ) END AS 金種50
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種10                 ,0) + WA_POS日別売上F.金種10                  ELSE ISNULL(A_日報事前入力F.金種10                  ,WA_POS日別売上F.金種10                 ) END AS 金種10
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種5                  ,0) + WA_POS日別売上F.金種5                   ELSE ISNULL(A_日報事前入力F.金種5                   ,WA_POS日別売上F.金種5                  ) END AS 金種5
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.金種1                  ,0) + WA_POS日別売上F.金種1                   ELSE ISNULL(A_日報事前入力F.金種1                   ,WA_POS日別売上F.金種1                  ) END AS 金種1
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.値割引税               ,0) + WA_POS日別売上F.値割引税                ELSE ISNULL(A_日報事前入力F.値割引税                ,WA_POS日別売上F.値割引税               ) END AS 値割引税
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.外税対象売上_標準税率分,0) + WA_POS日別売上F.外税対象売上_標準税率分 ELSE ISNULL(A_日報事前入力F.外税対象売上_標準税率分 ,WA_POS日別売上F.外税対象売上_標準税率分) END AS 外税対象売上_標準税率分
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.外税対象売上_軽減税率分,0) + WA_POS日別売上F.外税対象売上_軽減税率分 ELSE ISNULL(A_日報事前入力F.外税対象売上_軽減税率分 ,WA_POS日別売上F.外税対象売上_軽減税率分) END AS 外税対象売上_軽減税率分
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.内税対象売上_標準税率分,0) + WA_POS日別売上F.内税対象売上_標準税率分 ELSE ISNULL(A_日報事前入力F.内税対象売上_標準税率分 ,WA_POS日別売上F.内税対象売上_標準税率分) END AS 内税対象売上_標準税率分
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.内税対象売上_軽減税率分,0) + WA_POS日別売上F.内税対象売上_軽減税率分 ELSE ISNULL(A_日報事前入力F.内税対象売上_軽減税率分 ,WA_POS日別売上F.内税対象売上_軽減税率分) END AS 内税対象売上_軽減税率分
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.消費税_標準税率分      ,0) + WA_POS日別売上F.消費税_標準税率分       ELSE ISNULL(A_日報事前入力F.消費税_標準税率分       ,WA_POS日別売上F.消費税_標準税率分      ) END AS 消費税_標準税率分
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.消費税_軽減税率分      ,0) + WA_POS日別売上F.消費税_軽減税率分       ELSE ISNULL(A_日報事前入力F.消費税_軽減税率分       ,WA_POS日別売上F.消費税_軽減税率分      ) END AS 消費税_軽減税率分
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.内税消費税_標準税率分  ,0) + WA_POS日別売上F.内税消費税_標準税率分   ELSE ISNULL(A_日報事前入力F.内税消費税_標準税率分   ,WA_POS日別売上F.内税消費税_標準税率分  ) END AS 内税消費税_標準税率分
	, CASE WHEN 日報事前入力データ登録区分 = 2 THEN ISNULL(A_日報事前入力F.内税消費税_軽減税率分  ,0) + WA_POS日別売上F.内税消費税_軽減税率分   ELSE ISNULL(A_日報事前入力F.内税消費税_軽減税率分   ,WA_POS日別売上F.内税消費税_軽減税率分  ) END AS 内税消費税_軽減税率分
	, WA_POS日別売上F.ﾕｰｻﾞID
	, WA_POS日別売上F.更新日付
FROM WA_POS日別売上F
INNER JOIN M_企業修正
ON M_企業修正.企業CD = WA_POS日別売上F.企業CD
LEFT JOIN A_日報事前入力F
ON A_日報事前入力F.企業CD = WA_POS日別売上F.企業CD
AND A_日報事前入力F.店舗CD = WA_POS日別売上F.店舗CD
AND A_日報事前入力F.売上日 = WA_POS日別売上F.売上日


GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO