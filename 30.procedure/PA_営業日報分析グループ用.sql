if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_営業日報分析グループ用]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_営業日報分析グループ用]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE PA_営業日報分析グループ用
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PA_営業日報分析グループ用
 *	機能概要	: 営業日報専用書式3用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *	戻値		: 年度4桁文字列
 *	備考		: 
 *	更新履歴	: Rev 19.9.6   No.19_010　営業日報売上と、メニューグループの差異解消(s-891) 新規作成 by 川村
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
		,メニューグループ1.[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称] AS [メニューグループ名1]
		,メニューグループ2.[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称] AS [メニューグループ名2]
		,メニューグループ3.[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称] AS [メニューグループ名3]
		,メニューグループ4.[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称] AS [メニューグループ名4]
		,(CASE WHEN メニューグループ合計.件数 > 5 THEN 'その他'+CAST(メニューグループ合計.件数 - 4 AS VARCHAR)+'件' ELSE メニューグループ5.[ﾒﾆｭｰｸﾞﾙｰﾌﾟ名称] END) AS [メニューグループ名5]
		,(CASE WHEN ISNULL([実績-売上金額],0)-ISNULL(メニューグループ合計.[金額],0) = 0 AND ISNULL([累計実績-売上金額],0)-ISNULL(メニューグループ合計.[累計],0) = 0 THEN '' ELSE '差額' END) AS メニューグループ名差額
		,メニューグループ1.[金額] AS [メニューグループ-金額1]
		,メニューグループ2.[金額] AS [メニューグループ-金額2]
		,メニューグループ3.[金額] AS [メニューグループ-金額3]
		,メニューグループ4.[金額] AS [メニューグループ-金額4]
		,メニューグループ5以上.[金額] AS [メニューグループ-金額5]
		,ISNULL([実績-売上金額],0) - ISNULL(メニューグループ合計.[金額],0) AS [メニューグループ-金額差額]
		,メニューグループ1.[累計] AS [メニューグループ-累計1]
		,メニューグループ2.[累計] AS [メニューグループ-累計2]
		,メニューグループ3.[累計] AS [メニューグループ-累計3]
		,メニューグループ4.[累計] AS [メニューグループ-累計4]
		,メニューグループ5以上.[累計] AS [メニューグループ-累計5]
		,ISNULL([累計実績-売上金額],0) - ISNULL(メニューグループ合計.[累計],0) AS [メニューグループ-累計差額]
		,(CASE WHEN ISNULL(メニューグループ合計.金額,0) = 0 THEN 0 ELSE CAST(メニューグループ1.[金額] AS NUMERIC(19,10))/CAST(メニューグループ合計.金額 AS NUMERIC(19,10)) END) AS [メニューグループ-構成比1]
		,(CASE WHEN ISNULL(メニューグループ合計.金額,0) = 0 THEN 0 ELSE CAST(メニューグループ2.[金額] AS NUMERIC(19,10))/CAST(メニューグループ合計.金額 AS NUMERIC(19,10)) END) AS [メニューグループ-構成比2]
		,(CASE WHEN ISNULL(メニューグループ合計.金額,0) = 0 THEN 0 ELSE CAST(メニューグループ3.[金額] AS NUMERIC(19,10))/CAST(メニューグループ合計.金額 AS NUMERIC(19,10)) END) AS [メニューグループ-構成比3]
		,(CASE WHEN ISNULL(メニューグループ合計.金額,0) = 0 THEN 0 ELSE CAST(メニューグループ4.[金額] AS NUMERIC(19,10))/CAST(メニューグループ合計.金額 AS NUMERIC(19,10)) END) AS [メニューグループ-構成比4]
		,(CASE WHEN ISNULL(メニューグループ合計.金額,0) = 0 THEN 0 ELSE CAST(メニューグループ5以上.[金額] AS NUMERIC(19,10))/CAST(メニューグループ合計.金額 AS NUMERIC(19,10)) END) AS [メニューグループ-構成比5]
		,'' AS [メニューグループ-構成比差額]
		,[実績-売上金額] AS [メニューグループ合計-金額]		-- メニューグループ合計.金額＋差額分
		,[累計実績-売上金額] AS [メニューグループ合計-累計] -- メニューグループ合計.累計＋差額分
		,大分類01.[大分類名称] AS [大分類名01]
		,大分類02.[大分類名称] AS [大分類名02]
		,大分類03.[大分類名称] AS [大分類名03]
		,大分類04.[大分類名称] AS [大分類名04]
		,大分類05.[大分類名称] AS [大分類名05]
		,大分類06.[大分類名称] AS [大分類名06]
		,大分類07.[大分類名称] AS [大分類名07]
		,大分類08.[大分類名称] AS [大分類名08]
		,大分類09.[大分類名称] AS [大分類名09]
		,(CASE WHEN 大分類合計.件数 > 10 THEN 'その他'+CAST(大分類合計.件数 - 9 AS VARCHAR)+'件' ELSE 大分類10.[大分類名称] END) AS [大分類名10]
		,大分類01.[金額] AS [大分類-金額01]
		,大分類02.[金額] AS [大分類-金額02]
		,大分類03.[金額] AS [大分類-金額03]
		,大分類04.[金額] AS [大分類-金額04]
		,大分類05.[金額] AS [大分類-金額05]
		,大分類06.[金額] AS [大分類-金額06]
		,大分類07.[金額] AS [大分類-金額07]
		,大分類08.[金額] AS [大分類-金額08]
		,大分類09.[金額] AS [大分類-金額09]
		,大分類10以上.[金額] AS [大分類-金額10]
		,大分類01.[累計] AS [大分類-累計01]
		,大分類02.[累計] AS [大分類-累計02]
		,大分類03.[累計] AS [大分類-累計03]
		,大分類04.[累計] AS [大分類-累計04]
		,大分類05.[累計] AS [大分類-累計05]
		,大分類06.[累計] AS [大分類-累計06]
		,大分類07.[累計] AS [大分類-累計07]
		,大分類08.[累計] AS [大分類-累計08]
		,大分類09.[累計] AS [大分類-累計09]
		,大分類10以上.[累計] AS [大分類-累計10]
		,(CASE WHEN ISNULL(大分類合計.[金額],0) = 0 THEN 0 ELSE CAST(大分類01.[金額] AS NUMERIC(19,10))/CAST(大分類合計.金額 AS NUMERIC(19,10)) END) AS [大分類-構成比01]
		,(CASE WHEN ISNULL(大分類合計.[金額],0) = 0 THEN 0 ELSE CAST(大分類02.[金額] AS NUMERIC(19,10))/CAST(大分類合計.金額 AS NUMERIC(19,10)) END) AS [大分類-構成比02]
		,(CASE WHEN ISNULL(大分類合計.[金額],0) = 0 THEN 0 ELSE CAST(大分類03.[金額] AS NUMERIC(19,10))/CAST(大分類合計.金額 AS NUMERIC(19,10)) END) AS [大分類-構成比03]
		,(CASE WHEN ISNULL(大分類合計.[金額],0) = 0 THEN 0 ELSE CAST(大分類04.[金額] AS NUMERIC(19,10))/CAST(大分類合計.金額 AS NUMERIC(19,10)) END) AS [大分類-構成比04]
		,(CASE WHEN ISNULL(大分類合計.[金額],0) = 0 THEN 0 ELSE CAST(大分類05.[金額] AS NUMERIC(19,10))/CAST(大分類合計.金額 AS NUMERIC(19,10)) END) AS [大分類-構成比05]
		,(CASE WHEN ISNULL(大分類合計.[金額],0) = 0 THEN 0 ELSE CAST(大分類06.[金額] AS NUMERIC(19,10))/CAST(大分類合計.金額 AS NUMERIC(19,10)) END) AS [大分類-構成比06]
		,(CASE WHEN ISNULL(大分類合計.[金額],0) = 0 THEN 0 ELSE CAST(大分類07.[金額] AS NUMERIC(19,10))/CAST(大分類合計.金額 AS NUMERIC(19,10)) END) AS [大分類-構成比07]
		,(CASE WHEN ISNULL(大分類合計.[金額],0) = 0 THEN 0 ELSE CAST(大分類08.[金額] AS NUMERIC(19,10))/CAST(大分類合計.金額 AS NUMERIC(19,10)) END) AS [大分類-構成比08]
		,(CASE WHEN ISNULL(大分類合計.[金額],0) = 0 THEN 0 ELSE CAST(大分類09.[金額] AS NUMERIC(19,10))/CAST(大分類合計.金額 AS NUMERIC(19,10)) END) AS [大分類-構成比09]
		,(CASE WHEN ISNULL(大分類合計.[金額],0) = 0 THEN 0 ELSE CAST(大分類10以上.[金額] AS NUMERIC(19,10))/CAST(大分類合計.金額 AS NUMERIC(19,10)) END) AS [大分類-構成比10]
		,大分類合計.[金額] AS [大分類合計-金額]
		,大分類合計.[累計] AS [大分類合計-累計]
		,分析グループ01.[分析グループ名称] AS [分析グループ名01]
		,分析グループ02.[分析グループ名称] AS [分析グループ名02]
		,分析グループ03.[分析グループ名称] AS [分析グループ名03]
		,分析グループ04.[分析グループ名称] AS [分析グループ名04]
		,分析グループ05.[分析グループ名称] AS [分析グループ名05]
		,分析グループ06.[分析グループ名称] AS [分析グループ名06]
		,分析グループ01.[売上] AS [分析グループ売上01]
		,分析グループ02.[売上] AS [分析グループ売上02]
		,分析グループ03.[売上] AS [分析グループ売上03]
		,分析グループ04.[売上] AS [分析グループ売上04]
		,分析グループ05.[売上] AS [分析グループ売上05]
		,分析グループ06.[売上] AS [分析グループ売上06]
		,分析グループ01.[原価] AS [分析グループ原価01]
		,分析グループ02.[原価] AS [分析グループ原価02]
		,分析グループ03.[原価] AS [分析グループ原価03]
		,分析グループ04.[原価] AS [分析グループ原価04]
		,分析グループ05.[原価] AS [分析グループ原価05]
		,分析グループ06.[原価] AS [分析グループ原価06]
		,(CASE WHEN ISNULL(分析グループ01.[売上],0) = 0 THEN 0 ELSE CAST(分析グループ01.[原価] AS NUMERIC(19,10))/CAST(分析グループ01.[売上] AS NUMERIC(19,10)) END) AS [分析グループ原価率01]
		,(CASE WHEN ISNULL(分析グループ02.[売上],0) = 0 THEN 0 ELSE CAST(分析グループ02.[原価] AS NUMERIC(19,10))/CAST(分析グループ02.[売上] AS NUMERIC(19,10)) END) AS [分析グループ原価率02]
		,(CASE WHEN ISNULL(分析グループ03.[売上],0) = 0 THEN 0 ELSE CAST(分析グループ03.[原価] AS NUMERIC(19,10))/CAST(分析グループ03.[売上] AS NUMERIC(19,10)) END) AS [分析グループ原価率03]
		,(CASE WHEN ISNULL(分析グループ04.[売上],0) = 0 THEN 0 ELSE CAST(分析グループ04.[原価] AS NUMERIC(19,10))/CAST(分析グループ04.[売上] AS NUMERIC(19,10)) END) AS [分析グループ原価率04]
		,(CASE WHEN ISNULL(分析グループ05.[売上],0) = 0 THEN 0 ELSE CAST(分析グループ05.[原価] AS NUMERIC(19,10))/CAST(分析グループ05.[売上] AS NUMERIC(19,10)) END) AS [分析グループ原価率05]
		,(CASE WHEN ISNULL(分析グループ06.[売上],0) = 0 THEN 0 ELSE CAST(分析グループ06.[原価] AS NUMERIC(19,10))/CAST(分析グループ06.[売上] AS NUMERIC(19,10)) END) AS [分析グループ原価率06]
		,分析グループ01.[累計売上] AS [分析グループ累計売上01]
		,分析グループ02.[累計売上] AS [分析グループ累計売上02]
		,分析グループ03.[累計売上] AS [分析グループ累計売上03]
		,分析グループ04.[累計売上] AS [分析グループ累計売上04]
		,分析グループ05.[累計売上] AS [分析グループ累計売上05]
		,分析グループ06.[累計売上] AS [分析グループ累計売上06]
		,分析グループ01.[累計原価] AS [分析グループ累計原価01]
		,分析グループ02.[累計原価] AS [分析グループ累計原価02]
		,分析グループ03.[累計原価] AS [分析グループ累計原価03]
		,分析グループ04.[累計原価] AS [分析グループ累計原価04]
		,分析グループ05.[累計原価] AS [分析グループ累計原価05]
		,分析グループ06.[累計原価] AS [分析グループ累計原価06]
		,(CASE WHEN ISNULL(分析グループ01.[累計売上],0) = 0 THEN 0 ELSE CAST(分析グループ01.[累計原価] AS NUMERIC(19,10))/CAST(分析グループ01.[累計売上] AS NUMERIC(19,10)) END) AS [分析グループ累計原価率01]
		,(CASE WHEN ISNULL(分析グループ02.[累計売上],0) = 0 THEN 0 ELSE CAST(分析グループ02.[累計原価] AS NUMERIC(19,10))/CAST(分析グループ02.[累計売上] AS NUMERIC(19,10)) END) AS [分析グループ累計原価率02]
		,(CASE WHEN ISNULL(分析グループ03.[累計売上],0) = 0 THEN 0 ELSE CAST(分析グループ03.[累計原価] AS NUMERIC(19,10))/CAST(分析グループ03.[累計売上] AS NUMERIC(19,10)) END) AS [分析グループ累計原価率03]
		,(CASE WHEN ISNULL(分析グループ04.[累計売上],0) = 0 THEN 0 ELSE CAST(分析グループ04.[累計原価] AS NUMERIC(19,10))/CAST(分析グループ04.[累計売上] AS NUMERIC(19,10)) END) AS [分析グループ累計原価率04]
		,(CASE WHEN ISNULL(分析グループ05.[累計売上],0) = 0 THEN 0 ELSE CAST(分析グループ05.[累計原価] AS NUMERIC(19,10))/CAST(分析グループ05.[累計売上] AS NUMERIC(19,10)) END) AS [分析グループ累計原価率05]
		,(CASE WHEN ISNULL(分析グループ06.[累計売上],0) = 0 THEN 0 ELSE CAST(分析グループ06.[累計原価] AS NUMERIC(19,10))/CAST(分析グループ06.[累計売上] AS NUMERIC(19,10)) END) AS [分析グループ累計原価率06]
		,分析グループ合計.[売上] AS [分析グループ合計-売上]
		,分析グループ合計.[原価] AS [分析グループ合計-原価]
		,(CASE WHEN ISNULL(分析グループ合計.[売上],0) = 0 THEN 0 ELSE CAST(分析グループ合計.[原価] AS NUMERIC(19,10))/CAST(分析グループ合計.[売上] AS NUMERIC(19,10)) END) AS [分析グループ合計-原価率]
		,分析グループ合計.[累計売上] AS [分析グループ合計-累計売上]
		,分析グループ合計.[累計原価] AS [分析グループ合計-累計原価]
		,(CASE WHEN ISNULL(分析グループ合計.[累計売上],0) = 0 THEN 0 ELSE CAST(分析グループ合計.[累計原価] AS NUMERIC(19,10))/CAST(分析グループ合計.[累計売上] AS NUMERIC(19,10)) END) AS [分析グループ合計-累計原価率]
		,[店長コメント]
		,[本部コメント]
	FROM [WTA_営業日報基本]
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰｸﾞﾙｰﾌﾟ別] AS メニューグループ1 ON メニューグループ1.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニューグループ1.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニューグループ1.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニューグループ1.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニューグループ1.[RANK] = 1
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰｸﾞﾙｰﾌﾟ別] AS メニューグループ2 ON メニューグループ2.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニューグループ2.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニューグループ2.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニューグループ2.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニューグループ2.[RANK] = 2
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰｸﾞﾙｰﾌﾟ別] AS メニューグループ3 ON メニューグループ3.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニューグループ3.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニューグループ3.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニューグループ3.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニューグループ3.[RANK] = 3
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰｸﾞﾙｰﾌﾟ別] AS メニューグループ4 ON メニューグループ4.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニューグループ4.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニューグループ4.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニューグループ4.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニューグループ4.[RANK] = 4
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰｸﾞﾙｰﾌﾟ別] AS メニューグループ5 ON メニューグループ5.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニューグループ5.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニューグループ5.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニューグループ5.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニューグループ5.[RANK] = 5
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],COUNT([ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]) AS 件数,SUM([金額]) AS 金額,SUM([累計]) AS 累計 FROM [WTA_営業日報ﾒﾆｭｰｸﾞﾙｰﾌﾟ別] WHERE [RANK] >= 5 GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD]
		) AS メニューグループ5以上
		 ON メニューグループ5以上.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
		AND メニューグループ5以上.[作成日時] = [WTA_営業日報基本].[作成日時]
		AND メニューグループ5以上.[企業CD] = [WTA_営業日報基本].[企業CD]
		AND メニューグループ5以上.[店舗CD] = [WTA_営業日報基本].[店舗CD]
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],COUNT([ﾒﾆｭｰｸﾞﾙｰﾌﾟCD]) AS 件数,SUM([金額]) AS 金額,SUM([累計]) AS 累計 FROM [WTA_営業日報ﾒﾆｭｰｸﾞﾙｰﾌﾟ別] GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD]
		) AS メニューグループ合計
		 ON メニューグループ合計.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
		AND メニューグループ合計.[作成日時] = [WTA_営業日報基本].[作成日時]
		AND メニューグループ合計.[企業CD] = [WTA_営業日報基本].[企業CD]
		AND メニューグループ合計.[店舗CD] = [WTA_営業日報基本].[店舗CD]
	LEFT JOIN [WTA_営業日報大分類別] AS 大分類01 ON 大分類01.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 大分類01.[作成日時] = [WTA_営業日報基本].[作成日時] AND 大分類01.[企業CD] = [WTA_営業日報基本].[企業CD] AND 大分類01.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 大分類01.[RANK] = 1
	LEFT JOIN [WTA_営業日報大分類別] AS 大分類02 ON 大分類02.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 大分類02.[作成日時] = [WTA_営業日報基本].[作成日時] AND 大分類02.[企業CD] = [WTA_営業日報基本].[企業CD] AND 大分類02.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 大分類02.[RANK] = 2
	LEFT JOIN [WTA_営業日報大分類別] AS 大分類03 ON 大分類03.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 大分類03.[作成日時] = [WTA_営業日報基本].[作成日時] AND 大分類03.[企業CD] = [WTA_営業日報基本].[企業CD] AND 大分類03.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 大分類03.[RANK] = 3
	LEFT JOIN [WTA_営業日報大分類別] AS 大分類04 ON 大分類04.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 大分類04.[作成日時] = [WTA_営業日報基本].[作成日時] AND 大分類04.[企業CD] = [WTA_営業日報基本].[企業CD] AND 大分類04.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 大分類04.[RANK] = 4
	LEFT JOIN [WTA_営業日報大分類別] AS 大分類05 ON 大分類05.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 大分類05.[作成日時] = [WTA_営業日報基本].[作成日時] AND 大分類05.[企業CD] = [WTA_営業日報基本].[企業CD] AND 大分類05.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 大分類05.[RANK] = 5
	LEFT JOIN [WTA_営業日報大分類別] AS 大分類06 ON 大分類06.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 大分類06.[作成日時] = [WTA_営業日報基本].[作成日時] AND 大分類06.[企業CD] = [WTA_営業日報基本].[企業CD] AND 大分類06.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 大分類06.[RANK] = 6
	LEFT JOIN [WTA_営業日報大分類別] AS 大分類07 ON 大分類07.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 大分類07.[作成日時] = [WTA_営業日報基本].[作成日時] AND 大分類07.[企業CD] = [WTA_営業日報基本].[企業CD] AND 大分類07.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 大分類07.[RANK] = 7
	LEFT JOIN [WTA_営業日報大分類別] AS 大分類08 ON 大分類08.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 大分類08.[作成日時] = [WTA_営業日報基本].[作成日時] AND 大分類08.[企業CD] = [WTA_営業日報基本].[企業CD] AND 大分類08.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 大分類08.[RANK] = 8
	LEFT JOIN [WTA_営業日報大分類別] AS 大分類09 ON 大分類09.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 大分類09.[作成日時] = [WTA_営業日報基本].[作成日時] AND 大分類09.[企業CD] = [WTA_営業日報基本].[企業CD] AND 大分類09.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 大分類09.[RANK] = 9
	LEFT JOIN [WTA_営業日報大分類別] AS 大分類10 ON 大分類10.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 大分類10.[作成日時] = [WTA_営業日報基本].[作成日時] AND 大分類10.[企業CD] = [WTA_営業日報基本].[企業CD] AND 大分類10.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 大分類10.[RANK] = 10
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],COUNT([大分類CD]) AS 件数,SUM([金額]) AS 金額,SUM([累計]) AS 累計 FROM [WTA_営業日報大分類別] WHERE [RANK] >= 10 GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD]
		) AS 大分類10以上
		 ON 大分類10以上.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
		AND 大分類10以上.[作成日時] = [WTA_営業日報基本].[作成日時]
		AND 大分類10以上.[企業CD] = [WTA_営業日報基本].[企業CD]
		AND 大分類10以上.[店舗CD] = [WTA_営業日報基本].[店舗CD]
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],COUNT([大分類CD]) AS 件数,SUM([金額]) AS 金額,SUM([累計]) AS 累計 FROM [WTA_営業日報大分類別] GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD]
		) AS 大分類合計
		 ON 大分類合計.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
		AND 大分類合計.[作成日時] = [WTA_営業日報基本].[作成日時]
		AND 大分類合計.[企業CD] = [WTA_営業日報基本].[企業CD]
		AND 大分類合計.[店舗CD] = [WTA_営業日報基本].[店舗CD]
	LEFT JOIN [WTA_営業日報分析グループ別] AS 分析グループ01 ON 分析グループ01.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 分析グループ01.[作成日時] = [WTA_営業日報基本].[作成日時] AND 分析グループ01.[企業CD] = [WTA_営業日報基本].[企業CD] AND 分析グループ01.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 分析グループ01.[RANK] = 1
	LEFT JOIN [WTA_営業日報分析グループ別] AS 分析グループ02 ON 分析グループ02.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 分析グループ02.[作成日時] = [WTA_営業日報基本].[作成日時] AND 分析グループ02.[企業CD] = [WTA_営業日報基本].[企業CD] AND 分析グループ02.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 分析グループ02.[RANK] = 2
	LEFT JOIN [WTA_営業日報分析グループ別] AS 分析グループ03 ON 分析グループ03.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 分析グループ03.[作成日時] = [WTA_営業日報基本].[作成日時] AND 分析グループ03.[企業CD] = [WTA_営業日報基本].[企業CD] AND 分析グループ03.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 分析グループ03.[RANK] = 3
	LEFT JOIN [WTA_営業日報分析グループ別] AS 分析グループ04 ON 分析グループ04.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 分析グループ04.[作成日時] = [WTA_営業日報基本].[作成日時] AND 分析グループ04.[企業CD] = [WTA_営業日報基本].[企業CD] AND 分析グループ04.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 分析グループ04.[RANK] = 4
	LEFT JOIN [WTA_営業日報分析グループ別] AS 分析グループ05 ON 分析グループ05.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 分析グループ05.[作成日時] = [WTA_営業日報基本].[作成日時] AND 分析グループ05.[企業CD] = [WTA_営業日報基本].[企業CD] AND 分析グループ05.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 分析グループ05.[RANK] = 5
	LEFT JOIN [WTA_営業日報分析グループ別] AS 分析グループ06 ON 分析グループ06.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 分析グループ06.[作成日時] = [WTA_営業日報基本].[作成日時] AND 分析グループ06.[企業CD] = [WTA_営業日報基本].[企業CD] AND 分析グループ06.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 分析グループ06.[RANK] = 6
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],COUNT([分析グループCD]) AS 件数,SUM([売上]) AS 売上,SUM([原価]) AS 原価,SUM([累計売上]) AS 累計売上,SUM([累計原価]) AS 累計原価 FROM [WTA_営業日報分析グループ別] GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD]
		) AS 分析グループ合計
		 ON 分析グループ合計.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
		AND 分析グループ合計.[作成日時] = [WTA_営業日報基本].[作成日時]
		AND 分析グループ合計.[企業CD] = [WTA_営業日報基本].[企業CD]
		AND 分析グループ合計.[店舗CD] = [WTA_営業日報基本].[店舗CD]
	WHERE [WTA_営業日報基本].[SESSIONID] = @varSessionID
	  AND [WTA_営業日報基本].[作成日時] = @varCreateDate
	ORDER BY SHEET_KEY

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
