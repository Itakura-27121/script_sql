if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_営業日報標準ﾃﾝﾌﾟﾚｰﾄ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_営業日報標準ﾃﾝﾌﾟﾚｰﾄ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE PA_営業日報標準ﾃﾝﾌﾟﾚｰﾄ
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PA_営業日報標準ﾃﾝﾌﾟﾚｰﾄ
 *	機能概要	: 営業日報標準ﾃﾝﾌﾟﾚｰﾄ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *	戻値		: 年度4桁文字列
 *	備考		: 
 *	更新履歴	: Rev 11.07.27 新規作成 by 吉村
 *				: Rev 12.4.11  M_売上業態基本を参照するように修正 No.303 新勤怠管理２次 by 吉村
 *				: Rev 13.2.4   No.12_035 SQLServer2008 検証 更新部分をPA_営業日報事前データ作成へ分割 by 吉村
 ************************************************************************/

	-- 営業日報標準データ取得
	SELECT
		 CAST([WTA_営業日報基本].[企業CD] * 10000 + [WTA_営業日報基本].[店舗CD] AS VARCHAR) AS SHEET_KEY
		,CAST([WTA_営業日報基本].[店舗CD] AS VARCHAR) + '_' + [WTA_営業日報基本].[店舗名称] AS SHEET_NAME
		,LEFT([WTA_営業日報基本].[作成日時], 16) AS [出力日付]
		,[対象日]
		,CASE WHEN [WTA_営業日報基本].[企業Lコード] IS NULL THEN '' ELSE '企業名　　：' END AS [企業Lラベル]
		,[WTA_営業日報基本].[企業Lコード]
		,[WTA_営業日報基本].[企業L名称]
		,[WTA_営業日報基本].[店舗CD] AS [店舗コード]
		,[WTA_営業日報基本].[店舗名称] AS [店舗名]
		,CASE WHEN [WTA_営業日報基本].[企業Rラベル] IS NULL THEN NULL ELSE [WTA_営業日報基本].[企業Rラベル] + ' ： ' END [企業Rラベル]
		,[WTA_営業日報基本].[企業Rコード]
		,[WTA_営業日報基本].[企業R名称]
		,[天候]
		,[担当者]
		,[売上実績情報]
		,CASE [WTA_営業日報基本].[人件費表示区分]
		 WHEN 0 THEN ''
		 WHEN 1 THEN '（人件費には交通費が含まれています）'
		 WHEN 2 THEN '（人件費にはカウント金額が含まれています）'
		 WHEN 3 THEN '（人件費には交通費とカウント金額が含まれています）'
		 END AS 人件費メッセージ
		,[予算-売上金額]
		,[予算-客数]
		,(CASE WHEN ISNULL([予算-客数],0) = 0 THEN 0 ELSE CAST([予算-売上金額] AS NUMERIC(19,10))/CAST([予算-客数] AS NUMERIC(19,10)) END) AS [予算-客単価]
		,[予算-人件費]
		,(CASE WHEN ISNULL([予算-売上金額],0) = 0 THEN 0 ELSE CAST([予算-人件費] AS NUMERIC(19,10))/CAST([予算-売上金額] AS NUMERIC(19,10)) END) AS [予算-人件費率]
		,[実績-売上金額]
		,[実績-客数]
		,(CASE WHEN ISNULL([実績-客数],0) = 0 THEN 0 ELSE CAST([実績-売上金額] AS NUMERIC(19,10))/CAST([実績-客数] AS NUMERIC(19,10)) END) AS [実績-客単価]
		,[実績-人件費]
		,(CASE WHEN ISNULL([実績-売上金額],0) = 0 THEN 0 ELSE CAST([実績-人件費] AS NUMERIC(19,10))/CAST([実績-売上金額] AS NUMERIC(19,10)) END) AS [実績-人件費率]
		,[実績-食材仕入]
		,(CASE WHEN ISNULL([実績-売上金額],0) = 0 THEN 0 ELSE CAST([実績-食材仕入] AS NUMERIC(19,10))/CAST([実績-売上金額] AS NUMERIC(19,10)) END) AS [実績-仕入率]
		,(CASE WHEN ISNULL([実績-売上金額],0) = 0 THEN 0 ELSE CAST(([実績-食材仕入] + [実績-人件費]) AS NUMERIC(19,10))/CAST([実績-売上金額] AS NUMERIC(19,10)) END) AS [実績-ＦＬ比率]
		,(CASE WHEN ISNULL([予算-売上金額],0) = 0 THEN 0 ELSE CAST([実績-売上金額] AS NUMERIC(19,10))/CAST([予算-売上金額] AS NUMERIC(19,10)) END) AS [予算比-売上金額]
		,(CASE WHEN ISNULL([予算-客数],0) = 0 THEN 0 ELSE CAST([実績-客数] AS NUMERIC(19,10))/CAST([予算-客数] AS NUMERIC(19,10)) END) AS [予算比-客数]
		,(CASE WHEN ISNULL([実績-客数],0) = 0 OR ISNULL([予算-売上金額],0) = 0 OR ISNULL([予算-客数],0) = 0 THEN 0 ELSE (CAST([実績-売上金額] AS NUMERIC(19,10))/CAST([実績-客数] AS NUMERIC(19,10)))/(CAST([予算-売上金額] AS NUMERIC(19,10))/CAST([予算-客数] AS NUMERIC(19,10))) END) AS [予算比-客単価]
		,(CASE WHEN ISNULL([予算-人件費],0) = 0 THEN 0 ELSE CAST([実績-人件費] AS NUMERIC(19,10))/CAST([予算-人件費] AS NUMERIC(19,10)) END) AS [予算比-人件費]
		,(CASE WHEN ISNULL([実績-売上金額],0) = 0 OR ISNULL([予算-人件費],0) = 0 OR ISNULL([予算-売上金額],0) = 0 THEN 0 ELSE (CAST([実績-人件費] AS NUMERIC(19,10))/CAST([実績-売上金額] AS NUMERIC(19,10)))/(CAST([予算-人件費] AS NUMERIC(19,10))/CAST([予算-売上金額] AS NUMERIC(19,10))) END) AS [予算比-人件費率]
		,(CASE WHEN ISNULL([前年実績-売上金額],0) = 0 THEN 0 ELSE CAST([実績-売上金額] AS NUMERIC(19,10))/CAST([前年実績-売上金額] AS NUMERIC(19,10)) END) AS [前年比-売上金額]
		,(CASE WHEN ISNULL([前年実績-客数],0) = 0 THEN 0 ELSE CAST([実績-客数] AS NUMERIC(19,10))/CAST([前年実績-客数] AS NUMERIC(19,10)) END) AS [前年比-客数]
		,(CASE WHEN ISNULL([実績-客数],0) = 0 OR ISNULL([前年実績-売上金額],0) = 0 OR ISNULL([前年実績-客数],0) = 0 THEN 0 ELSE (CAST([実績-売上金額] AS NUMERIC(19,10))/CAST([実績-客数] AS NUMERIC(19,10)))/(CAST([前年実績-売上金額] AS NUMERIC(19,10))/CAST([前年実績-客数] AS NUMERIC(19,10))) END) AS [前年比-客単価]
		,(CASE WHEN ISNULL([前年実績-人件費],0) = 0 THEN 0 ELSE CAST([実績-人件費] AS NUMERIC(19,10))/CAST([前年実績-人件費] AS NUMERIC(19,10)) END) AS [前年比-人件費]
		,(CASE WHEN ISNULL([実績-売上金額],0) = 0 OR ISNULL([前年実績-人件費],0) = 0 OR ISNULL([前年実績-売上金額],0) = 0 THEN 0 ELSE (CAST([実績-人件費] AS NUMERIC(19,10))/CAST([実績-売上金額] AS NUMERIC(19,10)))/(CAST([前年実績-人件費] AS NUMERIC(19,10))/CAST([前年実績-売上金額] AS NUMERIC(19,10))) END) AS [前年比-人件費率]
		,(CASE WHEN ISNULL([前年実績-食材仕入],0) = 0 THEN 0 ELSE CAST([実績-食材仕入] AS NUMERIC(19,10))/CAST([前年実績-食材仕入] AS NUMERIC(19,10)) END) AS [前年比-食材仕入]
		,(CASE WHEN ISNULL([実績-売上金額],0) = 0 OR ISNULL([前年実績-食材仕入],0) = 0 OR ISNULL([前年実績-売上金額],0) = 0 THEN 0 ELSE (CAST([実績-食材仕入] AS NUMERIC(19,10))/CAST([実績-売上金額] AS NUMERIC(19,10)))/(CAST([前年実績-食材仕入] AS NUMERIC(19,10))/CAST([前年実績-売上金額] AS NUMERIC(19,10))) END) AS [前年比-仕入率]
		,(CASE WHEN ISNULL([実績-売上金額],0) = 0 OR ISNULL([前年実績-食材仕入],0) + ISNULL([前年実績-人件費],0) = 0 OR ISNULL([前年実績-売上金額],0) = 0 THEN 0 ELSE (CAST([実績-食材仕入] + [実績-人件費] AS NUMERIC(19,10))/CAST([実績-売上金額] AS NUMERIC(19,10)))/(CAST([前年実績-食材仕入] + [前年実績-人件費] AS NUMERIC(19,10))/CAST([前年実績-売上金額] AS NUMERIC(19,10))) END) AS [前年比-ＦＬ比率]
		,[累計予算-売上金額]
		,[累計予算-客数]
		,(CASE WHEN ISNULL([累計予算-客数],0) = 0 THEN 0 ELSE CAST([累計予算-売上金額] AS NUMERIC(19,10))/CAST([累計予算-客数] AS NUMERIC(19,10)) END) AS [累計予算-客単価]
		,[累計予算-人件費]
		,(CASE WHEN ISNULL([累計予算-売上金額],0) = 0 THEN 0 ELSE CAST([累計予算-人件費] AS NUMERIC(19,10))/CAST([累計予算-売上金額] AS NUMERIC(19,10)) END) AS [累計予算-人件費率]
		,[累計実績-売上金額]
		,[累計実績-客数]
		,(CASE WHEN ISNULL([累計実績-客数],0) = 0 THEN 0 ELSE CAST([累計実績-売上金額] AS NUMERIC(19,10))/CAST([累計実績-客数] AS NUMERIC(19,10)) END) AS [累計実績-客単価]
		,[累計実績-人件費]
		,(CASE WHEN ISNULL([累計実績-売上金額],0) = 0 THEN 0 ELSE CAST([累計実績-人件費] AS NUMERIC(19,10))/CAST([累計実績-売上金額] AS NUMERIC(19,10)) END) AS [累計実績-人件費率]
		,[累計実績-食材仕入]
		,(CASE WHEN ISNULL([累計実績-売上金額],0) = 0 THEN 0 ELSE CAST([累計実績-食材仕入] AS NUMERIC(19,10))/CAST([累計実績-売上金額] AS NUMERIC(19,10)) END) AS [累計実績-仕入率]
		,(CASE WHEN ISNULL([累計実績-売上金額],0) = 0 THEN 0 ELSE CAST(([累計実績-食材仕入] + [累計実績-人件費]) AS NUMERIC(19,10))/CAST([累計実績-売上金額] AS NUMERIC(19,10)) END) AS [累計実績-ＦＬ比率]
		,(CASE WHEN ISNULL([累計予算-売上金額],0) = 0 THEN 0 ELSE CAST([累計実績-売上金額] AS NUMERIC(19,10))/CAST([累計予算-売上金額] AS NUMERIC(19,10)) END) AS [累計達成率-売上金額]
		,(CASE WHEN ISNULL([累計予算-客数],0) = 0 THEN 0 ELSE CAST([累計実績-客数] AS NUMERIC(19,10))/CAST([累計予算-客数] AS NUMERIC(19,10)) END) AS [累計達成率-客数]
		,(CASE WHEN ISNULL([累計実績-客数],0) = 0 OR ISNULL([累計予算-売上金額],0) = 0 OR ISNULL([累計予算-客数],0) = 0 THEN 0 ELSE (CAST([累計実績-売上金額] AS NUMERIC(19,10))/CAST([累計実績-客数] AS NUMERIC(19,10)))/(CAST([累計予算-売上金額] AS NUMERIC(19,10))/CAST([累計予算-客数] AS NUMERIC(19,10))) END) AS [累計達成率-客単価]
		,(CASE WHEN ISNULL([累計予算-人件費],0) = 0 THEN 0 ELSE CAST([累計実績-人件費] AS NUMERIC(19,10))/CAST([累計予算-人件費] AS NUMERIC(19,10)) END) AS [累計達成率-人件費]
		,(CASE WHEN ISNULL([累計実績-売上金額],0) = 0 OR ISNULL([累計予算-人件費],0) = 0 OR ISNULL([累計予算-売上金額],0) = 0 THEN 0 ELSE (CAST([累計実績-人件費] AS NUMERIC(19,10))/CAST([累計実績-売上金額] AS NUMERIC(19,10)))/(CAST([累計予算-人件費] AS NUMERIC(19,10))/CAST([累計予算-売上金額] AS NUMERIC(19,10))) END) AS [累計達成率-人件費率]
		,(CASE WHEN ISNULL([前年累計実績-売上金額],0) = 0 THEN 0 ELSE CAST([累計実績-売上金額] AS NUMERIC(19,10))/CAST([前年累計実績-売上金額] AS NUMERIC(19,10)) END) AS [累計前年比-売上金額]
		,(CASE WHEN ISNULL([前年累計実績-客数],0) = 0 THEN 0 ELSE CAST([累計実績-客数] AS NUMERIC(19,10))/CAST([前年累計実績-客数] AS NUMERIC(19,10)) END) AS [累計前年比-客数]
		,(CASE WHEN ISNULL([累計実績-客数],0) = 0 OR ISNULL([前年累計実績-売上金額],0) = 0 OR ISNULL([前年累計実績-客数],0) = 0 THEN 0 ELSE (CAST([累計実績-売上金額] AS NUMERIC(19,10))/CAST([累計実績-客数] AS NUMERIC(19,10)))/(CAST([前年累計実績-売上金額] AS NUMERIC(19,10))/CAST([前年累計実績-客数] AS NUMERIC(19,10))) END) AS [累計前年比-客単価]
		,(CASE WHEN ISNULL([前年累計実績-人件費],0) = 0 THEN 0 ELSE CAST([累計実績-人件費] AS NUMERIC(19,10))/CAST([前年累計実績-人件費] AS NUMERIC(19,10)) END) AS [累計前年比-人件費]
		,(CASE WHEN ISNULL([累計実績-売上金額],0) = 0 OR ISNULL([前年累計実績-人件費],0) = 0 OR ISNULL([前年累計実績-売上金額],0) = 0 THEN 0 ELSE (CAST([累計実績-人件費] AS NUMERIC(19,10))/CAST([累計実績-売上金額] AS NUMERIC(19,10)))/(CAST([前年累計実績-人件費] AS NUMERIC(19,10))/CAST([前年累計実績-売上金額] AS NUMERIC(19,10))) END) AS [累計前年比-人件費率]
		,(CASE WHEN ISNULL([前年累計実績-食材仕入],0) = 0 THEN 0 ELSE CAST([累計実績-食材仕入] AS NUMERIC(19,10))/CAST([前年累計実績-食材仕入] AS NUMERIC(19,10)) END) AS [累計前年比-食材仕入]
		,(CASE WHEN ISNULL([累計実績-売上金額],0) = 0 OR ISNULL([前年累計実績-食材仕入],0) = 0 OR ISNULL([前年累計実績-売上金額],0) = 0 THEN 0 ELSE (CAST([累計実績-食材仕入] AS NUMERIC(19,10))/CAST([累計実績-売上金額] AS NUMERIC(19,10)))/(CAST([前年累計実績-食材仕入] AS NUMERIC(19,10))/CAST([前年累計実績-売上金額] AS NUMERIC(19,10))) END) AS [累計前年比-仕入率]
		,(CASE WHEN ISNULL([累計実績-売上金額],0) = 0 OR ISNULL([前年累計実績-食材仕入],0) + ISNULL([前年累計実績-人件費],0) = 0 OR ISNULL([前年累計実績-売上金額],0) = 0 THEN 0 ELSE (CAST([累計実績-食材仕入] + [累計実績-人件費] AS NUMERIC(19,10))/CAST([累計実績-売上金額] AS NUMERIC(19,10)))/(CAST([前年累計実績-食材仕入] + [前年累計実績-人件費] AS NUMERIC(19,10))/CAST([前年累計実績-売上金額] AS NUMERIC(19,10))) END) AS [累計前年比-ＦＬ比率]
		,(CASE WHEN メニューグループ合計.件数 > 5 THEN メニューグループ合計.件数 - 5 ELSE 0 END) AS [メニューグループその他件数]
		,メニューグループ1.[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称] AS [メニューグループ名1]
		,メニューグループ2.[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称] AS [メニューグループ名2]
		,メニューグループ3.[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称] AS [メニューグループ名3]
		,メニューグループ4.[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称] AS [メニューグループ名4]
		,メニューグループ5.[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称] AS [メニューグループ名5]
		,メニューグループ1.[金額] AS [メニューグループ-金額1]
		,メニューグループ2.[金額] AS [メニューグループ-金額2]
		,メニューグループ3.[金額] AS [メニューグループ-金額3]
		,メニューグループ4.[金額] AS [メニューグループ-金額4]
		,メニューグループ5.[金額] AS [メニューグループ-金額5]
		,メニューグループ1.[累計] AS [メニューグループ-累計1]
		,メニューグループ2.[累計] AS [メニューグループ-累計2]
		,メニューグループ3.[累計] AS [メニューグループ-累計3]
		,メニューグループ4.[累計] AS [メニューグループ-累計4]
		,メニューグループ5.[累計] AS [メニューグループ-累計5]
		,(CASE WHEN ISNULL(メニューグループ合計.金額,0) = 0 THEN 0 ELSE CAST(メニューグループ1.[金額] AS NUMERIC(19,10))/CAST(メニューグループ合計.金額 AS NUMERIC(19,10)) END) AS [メニューグループ-構成比1]
		,(CASE WHEN ISNULL(メニューグループ合計.金額,0) = 0 THEN 0 ELSE CAST(メニューグループ2.[金額] AS NUMERIC(19,10))/CAST(メニューグループ合計.金額 AS NUMERIC(19,10)) END) AS [メニューグループ-構成比2]
		,(CASE WHEN ISNULL(メニューグループ合計.金額,0) = 0 THEN 0 ELSE CAST(メニューグループ3.[金額] AS NUMERIC(19,10))/CAST(メニューグループ合計.金額 AS NUMERIC(19,10)) END) AS [メニューグループ-構成比3]
		,(CASE WHEN ISNULL(メニューグループ合計.金額,0) = 0 THEN 0 ELSE CAST(メニューグループ4.[金額] AS NUMERIC(19,10))/CAST(メニューグループ合計.金額 AS NUMERIC(19,10)) END) AS [メニューグループ-構成比4]
		,(CASE WHEN ISNULL(メニューグループ合計.金額,0) = 0 THEN 0 ELSE CAST(メニューグループ5.[金額] AS NUMERIC(19,10))/CAST(メニューグループ合計.金額 AS NUMERIC(19,10)) END) AS [メニューグループ-構成比5]
		,メニューグループ合計.金額 AS [メニューグループ合計-金額]
		,メニューグループ合計.累計 AS [メニューグループ合計-累計]
		,(CASE WHEN メニュー部門合計.件数 > 23 THEN メニュー部門合計.件数 - 23 ELSE 0 END) AS [メニュー部門その他件数]
		,メニュー部門01.[ﾒﾆｭｰ部門名称] AS [メニュー部門名01]
		,メニュー部門02.[ﾒﾆｭｰ部門名称] AS [メニュー部門名02]
		,メニュー部門03.[ﾒﾆｭｰ部門名称] AS [メニュー部門名03]
		,メニュー部門04.[ﾒﾆｭｰ部門名称] AS [メニュー部門名04]
		,メニュー部門05.[ﾒﾆｭｰ部門名称] AS [メニュー部門名05]
		,メニュー部門06.[ﾒﾆｭｰ部門名称] AS [メニュー部門名06]
		,メニュー部門07.[ﾒﾆｭｰ部門名称] AS [メニュー部門名07]
		,メニュー部門08.[ﾒﾆｭｰ部門名称] AS [メニュー部門名08]
		,メニュー部門09.[ﾒﾆｭｰ部門名称] AS [メニュー部門名09]
		,メニュー部門10.[ﾒﾆｭｰ部門名称] AS [メニュー部門名10]
		,メニュー部門11.[ﾒﾆｭｰ部門名称] AS [メニュー部門名11]
		,メニュー部門12.[ﾒﾆｭｰ部門名称] AS [メニュー部門名12]
		,メニュー部門13.[ﾒﾆｭｰ部門名称] AS [メニュー部門名13]
		,メニュー部門14.[ﾒﾆｭｰ部門名称] AS [メニュー部門名14]
		,メニュー部門15.[ﾒﾆｭｰ部門名称] AS [メニュー部門名15]
		,メニュー部門16.[ﾒﾆｭｰ部門名称] AS [メニュー部門名16]
		,メニュー部門17.[ﾒﾆｭｰ部門名称] AS [メニュー部門名17]
		,メニュー部門18.[ﾒﾆｭｰ部門名称] AS [メニュー部門名18]
		,メニュー部門19.[ﾒﾆｭｰ部門名称] AS [メニュー部門名19]
		,メニュー部門20.[ﾒﾆｭｰ部門名称] AS [メニュー部門名20]
		,メニュー部門21.[ﾒﾆｭｰ部門名称] AS [メニュー部門名21]
		,メニュー部門22.[ﾒﾆｭｰ部門名称] AS [メニュー部門名22]
		,メニュー部門23.[ﾒﾆｭｰ部門名称] AS [メニュー部門名23]
		,メニュー部門01.金額 AS [メニュー部門-金額01]
		,メニュー部門02.金額 AS [メニュー部門-金額02]
		,メニュー部門03.金額 AS [メニュー部門-金額03]
		,メニュー部門04.金額 AS [メニュー部門-金額04]
		,メニュー部門05.金額 AS [メニュー部門-金額05]
		,メニュー部門06.金額 AS [メニュー部門-金額06]
		,メニュー部門07.金額 AS [メニュー部門-金額07]
		,メニュー部門08.金額 AS [メニュー部門-金額08]
		,メニュー部門09.金額 AS [メニュー部門-金額09]
		,メニュー部門10.金額 AS [メニュー部門-金額10]
		,メニュー部門11.金額 AS [メニュー部門-金額11]
		,メニュー部門12.金額 AS [メニュー部門-金額12]
		,メニュー部門13.金額 AS [メニュー部門-金額13]
		,メニュー部門14.金額 AS [メニュー部門-金額14]
		,メニュー部門15.金額 AS [メニュー部門-金額15]
		,メニュー部門16.金額 AS [メニュー部門-金額16]
		,メニュー部門17.金額 AS [メニュー部門-金額17]
		,メニュー部門18.金額 AS [メニュー部門-金額18]
		,メニュー部門19.金額 AS [メニュー部門-金額19]
		,メニュー部門20.金額 AS [メニュー部門-金額20]
		,メニュー部門21.金額 AS [メニュー部門-金額21]
		,メニュー部門22.金額 AS [メニュー部門-金額22]
		,メニュー部門23.金額 AS [メニュー部門-金額23]
		,(CASE WHEN ISNULL([予算-労働時間],0) = 0 THEN 0 ELSE CAST([予算-売上金額] AS NUMERIC(19,10))/CAST([予算-労働時間] AS NUMERIC(19,10)) END) AS [予算-人時売上高]
		,(CASE WHEN ISNULL([予算-労働時間],0) = 0 THEN 0 ELSE CAST([予算-客数] AS NUMERIC(19,10))/CAST([予算-労働時間] AS NUMERIC(19,10)) END) AS [予算-人時接客数]
		,[予算-労働時間]
		,(CASE WHEN ISNULL([実績-労働時間],0) = 0 THEN 0 ELSE CAST([実績-売上金額] AS NUMERIC(19,10))/CAST([実績-労働時間] AS NUMERIC(19,10)) END) AS [実績-人時売上高]
		,(CASE WHEN ISNULL([実績-労働時間],0) = 0 THEN 0 ELSE CAST([実績-客数] AS NUMERIC(19,10))/CAST([実績-労働時間] AS NUMERIC(19,10)) END) AS [実績-人時接客数]
		,[実績-労働時間]
		,[実績-販売管理費]
		,[実績-食材仕入] AS [実績-仕入合計]
		,(CASE WHEN ISNULL([実績-労働時間],0) = 0 OR ISNULL([予算-売上金額],0) = 0 OR ISNULL([予算-労働時間],0) = 0 THEN 0 ELSE (CAST([実績-売上金額] AS NUMERIC(19,10))/CAST([実績-労働時間] AS NUMERIC(19,10)))/(CAST([予算-売上金額] AS NUMERIC(19,10))/CAST([予算-労働時間] AS NUMERIC(19,10))) END) AS [予算比-人時売上高]
		,(CASE WHEN ISNULL([実績-労働時間],0) = 0 OR ISNULL([予算-客数],0) = 0 OR ISNULL([予算-労働時間],0) = 0 THEN 0 ELSE (CAST([実績-客数] AS NUMERIC(19,10))/CAST([実績-労働時間] AS NUMERIC(19,10)))/(CAST([予算-客数] AS NUMERIC(19,10))/CAST([予算-労働時間] AS NUMERIC(19,10))) END) AS [予算比-人時接客数]
		,(CASE WHEN ISNULL([予算-労働時間],0) = 0 THEN 0 ELSE CAST([実績-労働時間] AS NUMERIC(19,10))/CAST([予算-労働時間] AS NUMERIC(19,10)) END) AS [予算比-労働時間]
		,(CASE WHEN 経費詳細合計.件数 > 4 THEN 経費詳細合計.件数 - 4 ELSE 0 END) AS [経費詳細その他件数]
		,経費詳細1.[科目名称] AS [経費詳細-科目名称1]
		,経費詳細2.[科目名称] AS [経費詳細-科目名称2]
		,経費詳細3.[科目名称] AS [経費詳細-科目名称3]
		,経費詳細4.[科目名称] AS [経費詳細-科目名称4]
		,経費詳細1.[前日] AS [経費詳細-前日1]
		,経費詳細2.[前日] AS [経費詳細-前日2]
		,経費詳細3.[前日] AS [経費詳細-前日3]
		,経費詳細4.[前日] AS [経費詳細-前日4]
		,経費詳細1.[当日] AS [経費詳細-当日1]
		,経費詳細2.[当日] AS [経費詳細-当日2]
		,経費詳細3.[当日] AS [経費詳細-当日3]
		,経費詳細4.[当日] AS [経費詳細-当日4]
		,経費詳細1.[使用量] AS [経費詳細-使用量1]
		,経費詳細2.[使用量] AS [経費詳細-使用量2]
		,経費詳細3.[使用量] AS [経費詳細-使用量3]
		,経費詳細4.[使用量] AS [経費詳細-使用量4]
		,経費詳細合計.前日 AS [経費詳細-前日合計]
		,経費詳細合計.当日 AS [経費詳細-当日合計]
		,経費詳細合計.使用量 AS [経費詳細-使用量合計]
		,日別時間売上08.[売上金額] AS [時間帯08時台-売上金額]
		,日別時間売上09.[売上金額] AS [時間帯09時台-売上金額]
		,日別時間売上10.[売上金額] AS [時間帯10時台-売上金額]
		,日別時間売上11.[売上金額] AS [時間帯11時台-売上金額]
		,日別時間売上12.[売上金額] AS [時間帯12時台-売上金額]
		,日別時間売上13.[売上金額] AS [時間帯13時台-売上金額]
		,日別時間売上14.[売上金額] AS [時間帯14時台-売上金額]
		,日別時間売上15.[売上金額] AS [時間帯15時台-売上金額]
		,日別時間売上16.[売上金額] AS [時間帯16時台-売上金額]
		,日別時間売上17.[売上金額] AS [時間帯17時台-売上金額]
		,日別時間売上18.[売上金額] AS [時間帯18時台-売上金額]
		,日別時間売上19.[売上金額] AS [時間帯19時台-売上金額]
		,日別時間売上20.[売上金額] AS [時間帯20時台-売上金額]
		,日別時間売上21.[売上金額] AS [時間帯21時台-売上金額]
		,日別時間売上22.[売上金額] AS [時間帯22時台-売上金額]
		,日別時間売上23.[売上金額] AS [時間帯23時台-売上金額]
		,日別時間売上00.[売上金額] AS [時間帯00時台-売上金額]
		,日別時間売上01.[売上金額] AS [時間帯01時台-売上金額]
		,日別時間売上02.[売上金額] AS [時間帯02時台-売上金額]
		,日別時間売上03.[売上金額] AS [時間帯03時台-売上金額]
		,日別時間売上１計.売上金額 AS [時間帯１計-売上金額]
		,日別時間売上２計.売上金額 AS [時間帯２計-売上金額]
		,日別時間売上他計.売上金額 AS [時間帯その他-売上金額]
		,日別時間売上合計.売上金額 AS [時間帯合計-売上金額]
		,日別時間売上08.[客数] AS [時間帯08時台-客数]
		,日別時間売上09.[客数] AS [時間帯09時台-客数]
		,日別時間売上10.[客数] AS [時間帯10時台-客数]
		,日別時間売上11.[客数] AS [時間帯11時台-客数]
		,日別時間売上12.[客数] AS [時間帯12時台-客数]
		,日別時間売上13.[客数] AS [時間帯13時台-客数]
		,日別時間売上14.[客数] AS [時間帯14時台-客数]
		,日別時間売上15.[客数] AS [時間帯15時台-客数]
		,日別時間売上16.[客数] AS [時間帯16時台-客数]
		,日別時間売上17.[客数] AS [時間帯17時台-客数]
		,日別時間売上18.[客数] AS [時間帯18時台-客数]
		,日別時間売上19.[客数] AS [時間帯19時台-客数]
		,日別時間売上20.[客数] AS [時間帯20時台-客数]
		,日別時間売上21.[客数] AS [時間帯21時台-客数]
		,日別時間売上22.[客数] AS [時間帯22時台-客数]
		,日別時間売上23.[客数] AS [時間帯23時台-客数]
		,日別時間売上00.[客数] AS [時間帯00時台-客数]
		,日別時間売上01.[客数] AS [時間帯01時台-客数]
		,日別時間売上02.[客数] AS [時間帯02時台-客数]
		,日別時間売上03.[客数] AS [時間帯03時台-客数]
		,日別時間売上１計.客数 AS [時間帯１計-客数]
		,日別時間売上２計.客数 AS [時間帯２計-客数]
		,日別時間売上他計.客数 AS [時間帯その他-客数]
		,日別時間売上合計.客数 AS [時間帯合計-客数]
		,(CASE WHEN ISNULL(日別時間売上08.[客数],0) = 0 THEN 0 ELSE 日別時間売上08.[売上金額]/日別時間売上08.[客数] END) AS [時間帯08時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上09.[客数],0) = 0 THEN 0 ELSE 日別時間売上09.[売上金額]/日別時間売上09.[客数] END) AS [時間帯09時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上10.[客数],0) = 0 THEN 0 ELSE 日別時間売上10.[売上金額]/日別時間売上10.[客数] END) AS [時間帯10時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上11.[客数],0) = 0 THEN 0 ELSE 日別時間売上11.[売上金額]/日別時間売上11.[客数] END) AS [時間帯11時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上12.[客数],0) = 0 THEN 0 ELSE 日別時間売上12.[売上金額]/日別時間売上12.[客数] END) AS [時間帯12時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上13.[客数],0) = 0 THEN 0 ELSE 日別時間売上13.[売上金額]/日別時間売上13.[客数] END) AS [時間帯13時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上14.[客数],0) = 0 THEN 0 ELSE 日別時間売上14.[売上金額]/日別時間売上14.[客数] END) AS [時間帯14時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上15.[客数],0) = 0 THEN 0 ELSE 日別時間売上15.[売上金額]/日別時間売上15.[客数] END) AS [時間帯15時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上16.[客数],0) = 0 THEN 0 ELSE 日別時間売上16.[売上金額]/日別時間売上16.[客数] END) AS [時間帯16時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上17.[客数],0) = 0 THEN 0 ELSE 日別時間売上17.[売上金額]/日別時間売上17.[客数] END) AS [時間帯17時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上18.[客数],0) = 0 THEN 0 ELSE 日別時間売上18.[売上金額]/日別時間売上18.[客数] END) AS [時間帯18時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上19.[客数],0) = 0 THEN 0 ELSE 日別時間売上19.[売上金額]/日別時間売上19.[客数] END) AS [時間帯19時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上20.[客数],0) = 0 THEN 0 ELSE 日別時間売上20.[売上金額]/日別時間売上20.[客数] END) AS [時間帯20時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上21.[客数],0) = 0 THEN 0 ELSE 日別時間売上21.[売上金額]/日別時間売上21.[客数] END) AS [時間帯21時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上22.[客数],0) = 0 THEN 0 ELSE 日別時間売上22.[売上金額]/日別時間売上22.[客数] END) AS [時間帯22時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上23.[客数],0) = 0 THEN 0 ELSE 日別時間売上23.[売上金額]/日別時間売上23.[客数] END) AS [時間帯23時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上00.[客数],0) = 0 THEN 0 ELSE 日別時間売上00.[売上金額]/日別時間売上00.[客数] END) AS [時間帯00時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上01.[客数],0) = 0 THEN 0 ELSE 日別時間売上01.[売上金額]/日別時間売上01.[客数] END) AS [時間帯01時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上02.[客数],0) = 0 THEN 0 ELSE 日別時間売上02.[売上金額]/日別時間売上02.[客数] END) AS [時間帯02時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上03.[客数],0) = 0 THEN 0 ELSE 日別時間売上03.[売上金額]/日別時間売上03.[客数] END) AS [時間帯03時台-客単価]
		,(CASE WHEN ISNULL(日別時間売上１計.客数,0) = 0 THEN 0 ELSE 日別時間売上１計.売上金額/日別時間売上１計.客数 END) AS [時間帯１計-客単価]
		,(CASE WHEN ISNULL(日別時間売上２計.客数,0) = 0 THEN 0 ELSE 日別時間売上２計.売上金額/日別時間売上２計.客数 END) AS [時間帯２計-客単価]
		,(CASE WHEN ISNULL(日別時間売上他計.客数,0) = 0 THEN 0 ELSE 日別時間売上他計.売上金額/日別時間売上他計.客数 END) AS [時間帯その他-客単価]
		,(CASE WHEN ISNULL(日別時間売上合計.客数,0) = 0 THEN 0 ELSE 日別時間売上合計.売上金額/日別時間売上合計.客数 END) AS [時間帯合計-客単価]
		,(CASE WHEN ISNULL(日別時間売上08.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上08.[人件費]/日別時間売上08.[売上金額] END) AS [時間帯08時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上09.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上09.[人件費]/日別時間売上09.[売上金額] END) AS [時間帯09時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上10.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上10.[人件費]/日別時間売上10.[売上金額] END) AS [時間帯10時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上11.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上11.[人件費]/日別時間売上11.[売上金額] END) AS [時間帯11時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上12.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上12.[人件費]/日別時間売上12.[売上金額] END) AS [時間帯12時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上13.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上13.[人件費]/日別時間売上13.[売上金額] END) AS [時間帯13時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上14.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上14.[人件費]/日別時間売上14.[売上金額] END) AS [時間帯14時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上15.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上15.[人件費]/日別時間売上15.[売上金額] END) AS [時間帯15時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上16.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上16.[人件費]/日別時間売上16.[売上金額] END) AS [時間帯16時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上17.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上17.[人件費]/日別時間売上17.[売上金額] END) AS [時間帯17時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上18.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上18.[人件費]/日別時間売上18.[売上金額] END) AS [時間帯18時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上19.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上19.[人件費]/日別時間売上19.[売上金額] END) AS [時間帯19時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上20.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上20.[人件費]/日別時間売上20.[売上金額] END) AS [時間帯20時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上21.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上21.[人件費]/日別時間売上21.[売上金額] END) AS [時間帯21時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上22.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上22.[人件費]/日別時間売上22.[売上金額] END) AS [時間帯22時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上23.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上23.[人件費]/日別時間売上23.[売上金額] END) AS [時間帯23時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上00.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上00.[人件費]/日別時間売上00.[売上金額] END) AS [時間帯00時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上01.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上01.[人件費]/日別時間売上01.[売上金額] END) AS [時間帯01時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上02.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上02.[人件費]/日別時間売上02.[売上金額] END) AS [時間帯02時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上03.[売上金額],0) = 0 THEN 0 ELSE 日別時間売上03.[人件費]/日別時間売上03.[売上金額] END) AS [時間帯03時台-人件費率]
		,(CASE WHEN ISNULL(日別時間売上１計.売上金額,0) = 0 THEN 0 ELSE 日別時間売上１計.人件費/日別時間売上１計.売上金額 END) AS [時間帯１計-人件費率]
		,(CASE WHEN ISNULL(日別時間売上２計.売上金額,0) = 0 THEN 0 ELSE 日別時間売上２計.人件費/日別時間売上２計.売上金額 END) AS [時間帯２計-人件費率]
		,(CASE WHEN ISNULL(日別時間売上他計.売上金額,0) = 0 THEN 0 ELSE 日別時間売上他計.人件費/日別時間売上他計.売上金額 END) AS [時間帯その他-人件費率]
		,(CASE WHEN ISNULL(日別時間売上合計.売上金額,0) = 0 THEN 0 ELSE 日別時間売上合計.人件費/日別時間売上合計.売上金額 END) AS [時間帯合計-人件費率]
		,[金種10000]
		,[金種5000]
		,[金種2000]
		,[金種1000]
		,[金種500]
		,[金種100]
		,[金種50]
		,[金種10]
		,[金種5]
		,[金種1]
		,[現金在高]
		,[手持在高]
		,[釣銭準備金]
		,[過不足]
		,[戻し]
		,[レジ訂正]
		,[小口現金]
		,[小口（前日残）]
		,[小口（残高）]
		,[店長コメント]
		,[本部コメント]
	FROM [WTA_営業日報基本]
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰｸﾞﾙｰﾌﾟ別] AS メニューグループ1 ON メニューグループ1.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニューグループ1.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニューグループ1.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニューグループ1.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニューグループ1.[RANK] = 1
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰｸﾞﾙｰﾌﾟ別] AS メニューグループ2 ON メニューグループ2.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニューグループ2.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニューグループ2.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニューグループ2.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニューグループ2.[RANK] = 2
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰｸﾞﾙｰﾌﾟ別] AS メニューグループ3 ON メニューグループ3.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニューグループ3.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニューグループ3.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニューグループ3.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニューグループ3.[RANK] = 3
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰｸﾞﾙｰﾌﾟ別] AS メニューグループ4 ON メニューグループ4.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニューグループ4.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニューグループ4.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニューグループ4.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニューグループ4.[RANK] = 4
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰｸﾞﾙｰﾌﾟ別] AS メニューグループ5 ON メニューグループ5.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニューグループ5.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニューグループ5.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニューグループ5.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニューグループ5.[RANK] = 5
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],COUNT([ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]) AS 件数,SUM([金額]) AS 金額,SUM([累計]) AS 累計 FROM [WTA_営業日報ﾒﾆｭｰｸﾞﾙｰﾌﾟ別] GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD]
		) AS メニューグループ合計
		 ON メニューグループ合計.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
		AND メニューグループ合計.[作成日時] = [WTA_営業日報基本].[作成日時]
		AND メニューグループ合計.[企業CD] = [WTA_営業日報基本].[企業CD]
		AND メニューグループ合計.[店舗CD] = [WTA_営業日報基本].[店舗CD]
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門01 ON メニュー部門01.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門01.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門01.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門01.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門01.[RANK] = 1
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門02 ON メニュー部門02.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門02.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門02.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門02.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門02.[RANK] = 2
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門03 ON メニュー部門03.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門03.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門03.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門03.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門03.[RANK] = 3
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門04 ON メニュー部門04.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門04.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門04.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門04.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門04.[RANK] = 4
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門05 ON メニュー部門05.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門05.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門05.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門05.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門05.[RANK] = 5
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門06 ON メニュー部門06.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門06.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門06.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門06.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門06.[RANK] = 6
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門07 ON メニュー部門07.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門07.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門07.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門07.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門07.[RANK] = 7
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門08 ON メニュー部門08.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門08.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門08.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門08.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門08.[RANK] = 8
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門09 ON メニュー部門09.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門09.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門09.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門09.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門09.[RANK] = 9
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門10 ON メニュー部門10.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門10.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門10.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門10.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門10.[RANK] = 10
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門11 ON メニュー部門11.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門11.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門11.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門11.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門11.[RANK] = 11
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門12 ON メニュー部門12.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門12.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門12.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門12.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門12.[RANK] = 12
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門13 ON メニュー部門13.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門13.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門13.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門13.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門13.[RANK] = 13
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門14 ON メニュー部門14.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門14.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門14.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門14.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門14.[RANK] = 14
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門15 ON メニュー部門15.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門15.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門15.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門15.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門15.[RANK] = 15
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門16 ON メニュー部門16.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門16.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門16.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門16.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門16.[RANK] = 16
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門17 ON メニュー部門17.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門17.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門17.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門17.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門17.[RANK] = 17
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門18 ON メニュー部門18.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門18.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門18.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門18.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門18.[RANK] = 18
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門19 ON メニュー部門19.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門19.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門19.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門19.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門19.[RANK] = 19
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門20 ON メニュー部門20.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門20.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門20.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門20.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門20.[RANK] = 20
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門21 ON メニュー部門21.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門21.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門21.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門21.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門21.[RANK] = 21
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門22 ON メニュー部門22.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門22.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門22.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門22.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門22.[RANK] = 22
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門23 ON メニュー部門23.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門23.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門23.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門23.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門23.[RANK] = 23
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],COUNT([ﾒﾆｭｰ部門CD]) AS 件数 FROM [WTA_営業日報ﾒﾆｭｰ部門別] GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD]
		) AS メニュー部門合計
		 ON メニュー部門合計.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
		AND メニュー部門合計.[作成日時] = [WTA_営業日報基本].[作成日時]
		AND メニュー部門合計.[企業CD] = [WTA_営業日報基本].[企業CD]
		AND メニュー部門合計.[店舗CD] = [WTA_営業日報基本].[店舗CD]
	LEFT JOIN [WTA_営業日報科目別] AS 経費詳細1 ON 経費詳細1.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費詳細1.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費詳細1.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費詳細1.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費詳細1.[RANK] = 1
	LEFT JOIN [WTA_営業日報科目別] AS 経費詳細2 ON 経費詳細2.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費詳細2.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費詳細2.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費詳細2.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費詳細2.[RANK] = 2
	LEFT JOIN [WTA_営業日報科目別] AS 経費詳細3 ON 経費詳細3.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費詳細3.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費詳細3.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費詳細3.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費詳細3.[RANK] = 3
	LEFT JOIN [WTA_営業日報科目別] AS 経費詳細4 ON 経費詳細4.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費詳細4.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費詳細4.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費詳細4.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費詳細4.[RANK] = 4
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],COUNT([科目CD]) AS 件数,SUM([前日]) AS 前日,SUM([当日]) AS 当日,SUM([使用量]) AS 使用量 FROM [WTA_営業日報科目別] GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD]
		) AS 経費詳細合計
		 ON 経費詳細合計.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
		AND 経費詳細合計.[作成日時] = [WTA_営業日報基本].[作成日時]
		AND 経費詳細合計.[企業CD] = [WTA_営業日報基本].[企業CD]
		AND 経費詳細合計.[店舗CD] = [WTA_営業日報基本].[店舗CD]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上08 ON 日別時間売上08.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上08.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上08.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上08.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上08.[時間] = 8
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上09 ON 日別時間売上09.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上09.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上09.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上09.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上09.[時間] = 9
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上10 ON 日別時間売上10.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上10.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上10.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上10.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上10.[時間] = 10
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上11 ON 日別時間売上11.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上11.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上11.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上11.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上11.[時間] = 11
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上12 ON 日別時間売上12.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上12.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上12.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上12.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上12.[時間] = 12
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上13 ON 日別時間売上13.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上13.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上13.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上13.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上13.[時間] = 13
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上14 ON 日別時間売上14.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上14.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上14.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上14.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上14.[時間] = 14
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上15 ON 日別時間売上15.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上15.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上15.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上15.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上15.[時間] = 15
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上16 ON 日別時間売上16.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上16.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上16.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上16.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上16.[時間] = 16
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上17 ON 日別時間売上17.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上17.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上17.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上17.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上17.[時間] = 17
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上18 ON 日別時間売上18.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上18.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上18.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上18.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上18.[時間] = 18
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上19 ON 日別時間売上19.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上19.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上19.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上19.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上19.[時間] = 19
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上20 ON 日別時間売上20.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上20.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上20.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上20.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上20.[時間] = 20
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上21 ON 日別時間売上21.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上21.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上21.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上21.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上21.[時間] = 21
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上22 ON 日別時間売上22.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上22.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上22.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上22.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上22.[時間] = 22
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上23 ON 日別時間売上23.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上23.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上23.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上23.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上23.[時間] = 23
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上00 ON 日別時間売上00.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上00.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上00.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上00.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上00.[時間] = 0
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上01 ON 日別時間売上01.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上01.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上01.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上01.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上01.[時間] = 1
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上02 ON 日別時間売上02.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上02.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上02.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上02.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上02.[時間] = 2
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上03 ON 日別時間売上03.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上03.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上03.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上03.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上03.[時間] = 3
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],SUM([売上金額]) AS 売上金額,SUM([客数]) AS 客数,SUM([人件費]) AS 人件費 FROM [WTA_営業日報時間帯別] WHERE [時間] >= 8 AND [時間] <= 17 GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD]
	) AS 日別時間売上１計
	  ON 日別時間売上１計.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
	 AND 日別時間売上１計.[作成日時] = [WTA_営業日報基本].[作成日時]
	 AND 日別時間売上１計.[企業CD] = [WTA_営業日報基本].[企業CD]
	 AND 日別時間売上１計.[店舗CD] = [WTA_営業日報基本].[店舗CD]
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],SUM([売上金額]) AS 売上金額,SUM([客数]) AS 客数,SUM([人件費]) AS 人件費 FROM [WTA_営業日報時間帯別] WHERE [時間] >= 18 OR [時間] <= 3 GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD]
	) AS 日別時間売上２計
	  ON 日別時間売上２計.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
	 AND 日別時間売上２計.[作成日時] = [WTA_営業日報基本].[作成日時]
	 AND 日別時間売上２計.[企業CD] = [WTA_営業日報基本].[企業CD]
	 AND 日別時間売上２計.[店舗CD] = [WTA_営業日報基本].[店舗CD]
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],SUM([売上金額]) AS 売上金額,SUM([客数]) AS 客数,SUM([人件費]) AS 人件費 FROM [WTA_営業日報時間帯別] WHERE [時間] >= 4 AND [時間] <= 7 GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD]
	) AS 日別時間売上他計
	  ON 日別時間売上他計.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
	 AND 日別時間売上他計.[作成日時] = [WTA_営業日報基本].[作成日時]
	 AND 日別時間売上他計.[企業CD] = [WTA_営業日報基本].[企業CD]
	 AND 日別時間売上他計.[店舗CD] = [WTA_営業日報基本].[店舗CD]
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],SUM([売上金額]) AS 売上金額,SUM([客数]) AS 客数,SUM([人件費]) AS 人件費 FROM [WTA_営業日報時間帯別] GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD]
	) AS 日別時間売上合計
	  ON 日別時間売上合計.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
	 AND 日別時間売上合計.[作成日時] = [WTA_営業日報基本].[作成日時]
	 AND 日別時間売上合計.[企業CD] = [WTA_営業日報基本].[企業CD]
	 AND 日別時間売上合計.[店舗CD] = [WTA_営業日報基本].[店舗CD]
	WHERE [WTA_営業日報基本].[SESSIONID] = @varSessionID
	  AND [WTA_営業日報基本].[作成日時] = @varCreateDate
	ORDER BY SHEET_KEY

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
