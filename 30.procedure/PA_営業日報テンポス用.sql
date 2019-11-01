if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_営業日報テンポス用]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_営業日報テンポス用]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PA_営業日報テンポス用
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PA_営業日報テンポス用
 *	機能概要	: 営業日報テンポス様用ﾃﾝﾌﾟﾚｰﾄ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *	戻値		: 年度4桁文字列
 *	備考		: 
 *	更新履歴	: Rev 12.4.11  新規作成 by 吉村
 *	        	: Rev 12.12.3  端数値引対応 by 土井
 *				: Rev 13.2.4   No.12_035 SQLServer2008 検証 更新部分をPA_営業日報テンポス用事前データ作成へ分割 by 吉村
 *				: Rev 16.1.27  No.15_060 取消項目追加及びレシート取消情報内訳機能(#182) by 藤本
 *				: Rev 18.4.19  No.18_011 棚卸数の原価への反映と食材管理マスタの改修(s-833) by 吉村
 ************************************************************************/

	-- 営業日報テンポス用データ取得
	SELECT
		 CAST([WTA_営業日報基本].[企業CD] * 10000 + [WTA_営業日報基本].[店舗CD] AS VARCHAR) AS SHEET_KEY
		,CAST([WTA_営業日報基本].[店舗CD] AS VARCHAR) + '_' + [WTA_営業日報基本].[店舗名称] AS SHEET_NAME
		,LEFT([WTA_営業日報基本].[作成日時], 16) AS [出力日付]
		,[WTA_営業日報基本].[対象日] AS [対象日]
		,CASE WHEN [WTA_営業日報基本].[企業Lコード] IS NULL THEN '' ELSE '企業名' END AS [企業Lラベル]
		,[WTA_営業日報基本].[企業Lコード]
		,[WTA_営業日報基本].[企業L名称]
		,[WTA_営業日報基本].[企業Rラベル]
		,[WTA_営業日報基本].[企業Rコード]
		,[WTA_営業日報基本].[企業R名称]
		,[WTA_営業日報基本].[店舗CD] AS [店舗コード]
		,[WTA_営業日報基本].[店舗名称]
		,[WTA_営業日報基本].[天候] AS [天候]
		,ISNULL([WTA_営業日報基本].[席数],0) AS [席数]
		,ISNULL([WTA_営業日報基本].[坪数],0) AS [坪数]
		,ISNULL([WTA_営業日報基本].[累計予算-売上金額],0) AS [当月予算]
		,CASE [WTA_営業日報基本].[人件費表示区分]
		 WHEN 0 THEN ''
		 WHEN 1 THEN '（※）人件費には交通費が含まれています'
		 WHEN 2 THEN '（※）人件費にはカウント金額が含まれています'
		 WHEN 3 THEN '（※）人件費には交通費とカウント金額が含まれています'
		 END AS 人件費メッセージ
		,ISNULL([WTA_営業日報テンポス].[分析金額],1) AS [分析金額]
		,CASE WHEN ([WTA_営業日報テンポス].[分析金額] = 0 OR [WTA_営業日報テンポス].[分析金額] = 1)
		 THEN ISNULL([WTA_営業日報テンポス].[日別-総売上],0)
		 ELSE ISNULL([WTA_営業日報テンポス].[日別-純売上],0)
		 END AS [日計-税抜売上]
		,ISNULL([WTA_営業日報テンポス].[日別-消費税],0) AS [日計-消費税]
		,ISNULL([WTA_営業日報テンポス].[日別-日予算],0) AS [日計-日予算]
		,ISNULL([WTA_営業日報テンポス].[日別-販促対象売上],0) AS [日計-販促対象売上]
		,ISNULL([WTA_営業日報テンポス].[日別-客数],0) AS [日計-客数]
		,CASE WHEN ([WTA_営業日報テンポス].[分析金額] = 0 OR [WTA_営業日報テンポス].[分析金額] = 1)
		 THEN ISNULL([WTA_営業日報テンポス].[累計-総売上],0)
		 ELSE ISNULL([WTA_営業日報テンポス].[累計-純売上],0)
		 END AS [累計-税抜売上]
		,ISNULL([WTA_営業日報テンポス].[累計-消費税],0) AS [累計-消費税]
		,ISNULL([WTA_営業日報テンポス].[累計-月予算],0) AS [累計-月予算]
		,ISNULL([WTA_営業日報テンポス].[累計-販促対象売上],0) AS [累計-販促対象売上]
		,ISNULL([WTA_営業日報テンポス].[累計-客数],0) AS [累計-客数]
		,ISNULL([WTA_営業日報テンポス].[日別-総売上],0) AS [レジレポート-総売上]
		,ISNULL([WTA_営業日報テンポス].[日別-サービス料],0) AS [レジレポート-サービス料]
		,ISNULL([WTA_営業日報テンポス].[日別-前値引],0) AS [レジレポート-前値引]
		,ISNULL([WTA_営業日報テンポス].[日別-後値引],0) AS [レジレポート-後値引]
		,ISNULL([WTA_営業日報テンポス].[日別-立替金],0) AS [レジレポート-立替金]
		,ISNULL([WTA_営業日報テンポス].[日別-現金：回数],0) AS [レジレポート-現金：回数]
		,ISNULL([WTA_営業日報テンポス].[日別-現金：金額],0) AS [レジレポート-現金：金額]
		,ISNULL([WTA_営業日報テンポス].[日別-クレジット：回数],0) AS [レジレポート-クレジット：回数]
		,ISNULL([WTA_営業日報テンポス].[日別-クレジット：金額],0) AS [レジレポート-クレジット：金額]
		,ISNULL([WTA_営業日報テンポス].[日別-その他：回数],0) AS [レジレポート-その他：回数]
		,ISNULL([WTA_営業日報テンポス].[日別-その他：金額],0) AS [レジレポート-その他：金額]
		,ISNULL([WTA_営業日報テンポス].[日別-戻し：回数],0) AS [レジレポート-戻し：回数]
		,ISNULL([WTA_営業日報テンポス].[日別-戻し：金額],0) AS [レジレポート-戻し：金額]
		,ISNULL([WTA_営業日報テンポス].[日別-訂正：回数],0) AS [レジレポート-訂正：回数]
		,ISNULL([WTA_営業日報テンポス].[日別-訂正：金額],0) AS [レジレポート-訂正：金額]
		,ISNULL([WTA_営業日報テンポス].[日別-ﾊﾝﾃﾞｨﾒﾆｭｰ取消：回数],0) AS [レジレポート-戻し-ﾊﾝﾃﾞｨﾒﾆｭｰ取消：回数]
		,ISNULL([WTA_営業日報テンポス].[日別-ﾊﾝﾃﾞｨﾒﾆｭｰ取消：金額],0) AS [レジレポート-戻し-ﾊﾝﾃﾞｨﾒﾆｭｰ取消：金額]
		,ISNULL([WTA_営業日報テンポス].[日別-会計前一括取消：回数],0) AS [レジレポート-訂正-会計前一括取消：回数]
		,ISNULL([WTA_営業日報テンポス].[日別-会計前一括取消：金額],0) AS [レジレポート-訂正-会計前一括取消：金額]
		,ISNULL([WTA_営業日報テンポス].[日別-組数],0) AS [レジレポート-組数]
		,ISNULL([WTA_営業日報テンポス].[日別-領収証発行金額],0) AS [レジレポート-領収証発行金額]
		,ISNULL([WTA_営業日報テンポス].[日別-入金金額],0) AS [レジレポート-入金金額01]
		,ISNULL([WTA_営業日報テンポス].[日別-出金金額],0) AS [レジレポート-出金金額01]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称01], [WTA_営業日報テンポス].[日別-売上区分明細企業名称01]) AS [レジレポート-売上区分明細名称01]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称02], [WTA_営業日報テンポス].[日別-売上区分明細企業名称02]) AS [レジレポート-売上区分明細名称02]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称03], [WTA_営業日報テンポス].[日別-売上区分明細企業名称03]) AS [レジレポート-売上区分明細名称03]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称04], [WTA_営業日報テンポス].[日別-売上区分明細企業名称04]) AS [レジレポート-売上区分明細名称04]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称05], [WTA_営業日報テンポス].[日別-売上区分明細企業名称05]) AS [レジレポート-売上区分明細名称05]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称06], [WTA_営業日報テンポス].[日別-売上区分明細企業名称06]) AS [レジレポート-売上区分明細名称06]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称07], [WTA_営業日報テンポス].[日別-売上区分明細企業名称07]) AS [レジレポート-売上区分明細名称07]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称08], [WTA_営業日報テンポス].[日別-売上区分明細企業名称08]) AS [レジレポート-売上区分明細名称08]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称09], [WTA_営業日報テンポス].[日別-売上区分明細企業名称09]) AS [レジレポート-売上区分明細名称09]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称10], [WTA_営業日報テンポス].[日別-売上区分明細企業名称10]) AS [レジレポート-売上区分明細名称10]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称11], [WTA_営業日報テンポス].[日別-売上区分明細企業名称11]) AS [レジレポート-売上区分明細名称11]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称12], [WTA_営業日報テンポス].[日別-売上区分明細企業名称12]) AS [レジレポート-売上区分明細名称12]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称13], [WTA_営業日報テンポス].[日別-売上区分明細企業名称13]) AS [レジレポート-売上区分明細名称13]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称14], [WTA_営業日報テンポス].[日別-売上区分明細企業名称14]) AS [レジレポート-売上区分明細名称14]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称15], [WTA_営業日報テンポス].[日別-売上区分明細企業名称15]) AS [レジレポート-売上区分明細名称15]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称16], [WTA_営業日報テンポス].[日別-売上区分明細企業名称16]) AS [レジレポート-売上区分明細名称16]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称17], [WTA_営業日報テンポス].[日別-売上区分明細企業名称17]) AS [レジレポート-売上区分明細名称17]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称18], [WTA_営業日報テンポス].[日別-売上区分明細企業名称18]) AS [レジレポート-売上区分明細名称18]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称19], [WTA_営業日報テンポス].[日別-売上区分明細企業名称19]) AS [レジレポート-売上区分明細名称19]
		,ISNULL([WTA_営業日報テンポス].[日別-売上区分明細名称20], [WTA_営業日報テンポス].[日別-売上区分明細企業名称20]) AS [レジレポート-売上区分明細名称20]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額01] AS [レジレポート-売上区分明細金額01]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額02] AS [レジレポート-売上区分明細金額02]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額03] AS [レジレポート-売上区分明細金額03]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額04] AS [レジレポート-売上区分明細金額04]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額05] AS [レジレポート-売上区分明細金額05]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額06] AS [レジレポート-売上区分明細金額06]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額07] AS [レジレポート-売上区分明細金額07]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額08] AS [レジレポート-売上区分明細金額08]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額09] AS [レジレポート-売上区分明細金額09]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額10] AS [レジレポート-売上区分明細金額10]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額11] AS [レジレポート-売上区分明細金額11]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額12] AS [レジレポート-売上区分明細金額12]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額13] AS [レジレポート-売上区分明細金額13]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額14] AS [レジレポート-売上区分明細金額14]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額15] AS [レジレポート-売上区分明細金額15]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額16] AS [レジレポート-売上区分明細金額16]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額17] AS [レジレポート-売上区分明細金額17]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額18] AS [レジレポート-売上区分明細金額18]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額19] AS [レジレポート-売上区分明細金額19]
		,[WTA_営業日報テンポス].[日別-売上区分明細金額20] AS [レジレポート-売上区分明細金額20]
		,[WTA_営業日報テンポス].[日別-その他金額] AS [レジレポート-その他金額]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-01] AS [１時間帯状況-時間-01]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-02] AS [１時間帯状況-時間-02]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-03] AS [１時間帯状況-時間-03]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-04] AS [１時間帯状況-時間-04]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-05] AS [１時間帯状況-時間-05]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-06] AS [１時間帯状況-時間-06]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-07] AS [１時間帯状況-時間-07]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-08] AS [１時間帯状況-時間-08]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-09] AS [１時間帯状況-時間-09]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-10] AS [１時間帯状況-時間-10]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-11] AS [１時間帯状況-時間-11]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-12] AS [１時間帯状況-時間-12]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-13] AS [１時間帯状況-時間-13]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-14] AS [１時間帯状況-時間-14]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-15] AS [１時間帯状況-時間-15]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-16] AS [１時間帯状況-時間-16]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-17] AS [１時間帯状況-時間-17]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-18] AS [１時間帯状況-時間-18]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-19] AS [１時間帯状況-時間-19]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-20] AS [１時間帯状況-時間-20]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-21] AS [１時間帯状況-時間-21]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-22] AS [１時間帯状況-時間-22]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-23] AS [１時間帯状況-時間-23]
		,[WTA_営業日報テンポス].[１時間帯状況-時間-24] AS [１時間帯状況-時間-24]
		,ISNULL(日別時間売上01.[売上金額], 0) AS [１時間帯状況-売上-01]
		,ISNULL(日別時間売上02.[売上金額], 0) AS [１時間帯状況-売上-02]
		,ISNULL(日別時間売上03.[売上金額], 0) AS [１時間帯状況-売上-03]
		,ISNULL(日別時間売上04.[売上金額], 0) AS [１時間帯状況-売上-04]
		,ISNULL(日別時間売上05.[売上金額], 0) AS [１時間帯状況-売上-05]
		,ISNULL(日別時間売上06.[売上金額], 0) AS [１時間帯状況-売上-06]
		,ISNULL(日別時間売上07.[売上金額], 0) AS [１時間帯状況-売上-07]
		,ISNULL(日別時間売上08.[売上金額], 0) AS [１時間帯状況-売上-08]
		,ISNULL(日別時間売上09.[売上金額], 0) AS [１時間帯状況-売上-09]
		,ISNULL(日別時間売上10.[売上金額], 0) AS [１時間帯状況-売上-10]
		,ISNULL(日別時間売上11.[売上金額], 0) AS [１時間帯状況-売上-11]
		,ISNULL(日別時間売上12.[売上金額], 0) AS [１時間帯状況-売上-12]
		,ISNULL(日別時間売上13.[売上金額], 0) AS [１時間帯状況-売上-13]
		,ISNULL(日別時間売上14.[売上金額], 0) AS [１時間帯状況-売上-14]
		,ISNULL(日別時間売上15.[売上金額], 0) AS [１時間帯状況-売上-15]
		,ISNULL(日別時間売上16.[売上金額], 0) AS [１時間帯状況-売上-16]
		,ISNULL(日別時間売上17.[売上金額], 0) AS [１時間帯状況-売上-17]
		,ISNULL(日別時間売上18.[売上金額], 0) AS [１時間帯状況-売上-18]
		,ISNULL(日別時間売上19.[売上金額], 0) AS [１時間帯状況-売上-19]
		,ISNULL(日別時間売上20.[売上金額], 0) AS [１時間帯状況-売上-20]
		,ISNULL(日別時間売上21.[売上金額], 0) AS [１時間帯状況-売上-21]
		,ISNULL(日別時間売上22.[売上金額], 0) AS [１時間帯状況-売上-22]
		,ISNULL(日別時間売上23.[売上金額], 0) AS [１時間帯状況-売上-23]
		,ISNULL(日別時間売上24.[売上金額], 0) AS [１時間帯状況-売上-24]
		,ISNULL(日別時間売上01.[組数], 0) AS [１時間帯状況-組数-01]
		,ISNULL(日別時間売上02.[組数], 0) AS [１時間帯状況-組数-02]
		,ISNULL(日別時間売上03.[組数], 0) AS [１時間帯状況-組数-03]
		,ISNULL(日別時間売上04.[組数], 0) AS [１時間帯状況-組数-04]
		,ISNULL(日別時間売上05.[組数], 0) AS [１時間帯状況-組数-05]
		,ISNULL(日別時間売上06.[組数], 0) AS [１時間帯状況-組数-06]
		,ISNULL(日別時間売上07.[組数], 0) AS [１時間帯状況-組数-07]
		,ISNULL(日別時間売上08.[組数], 0) AS [１時間帯状況-組数-08]
		,ISNULL(日別時間売上09.[組数], 0) AS [１時間帯状況-組数-09]
		,ISNULL(日別時間売上10.[組数], 0) AS [１時間帯状況-組数-10]
		,ISNULL(日別時間売上11.[組数], 0) AS [１時間帯状況-組数-11]
		,ISNULL(日別時間売上12.[組数], 0) AS [１時間帯状況-組数-12]
		,ISNULL(日別時間売上13.[組数], 0) AS [１時間帯状況-組数-13]
		,ISNULL(日別時間売上14.[組数], 0) AS [１時間帯状況-組数-14]
		,ISNULL(日別時間売上15.[組数], 0) AS [１時間帯状況-組数-15]
		,ISNULL(日別時間売上16.[組数], 0) AS [１時間帯状況-組数-16]
		,ISNULL(日別時間売上17.[組数], 0) AS [１時間帯状況-組数-17]
		,ISNULL(日別時間売上18.[組数], 0) AS [１時間帯状況-組数-18]
		,ISNULL(日別時間売上19.[組数], 0) AS [１時間帯状況-組数-19]
		,ISNULL(日別時間売上20.[組数], 0) AS [１時間帯状況-組数-20]
		,ISNULL(日別時間売上21.[組数], 0) AS [１時間帯状況-組数-21]
		,ISNULL(日別時間売上22.[組数], 0) AS [１時間帯状況-組数-22]
		,ISNULL(日別時間売上23.[組数], 0) AS [１時間帯状況-組数-23]
		,ISNULL(日別時間売上24.[組数], 0) AS [１時間帯状況-組数-24]
		,ISNULL(日別時間売上01.[客数], 0) AS [１時間帯状況-客数-01]
		,ISNULL(日別時間売上02.[客数], 0) AS [１時間帯状況-客数-02]
		,ISNULL(日別時間売上03.[客数], 0) AS [１時間帯状況-客数-03]
		,ISNULL(日別時間売上04.[客数], 0) AS [１時間帯状況-客数-04]
		,ISNULL(日別時間売上05.[客数], 0) AS [１時間帯状況-客数-05]
		,ISNULL(日別時間売上06.[客数], 0) AS [１時間帯状況-客数-06]
		,ISNULL(日別時間売上07.[客数], 0) AS [１時間帯状況-客数-07]
		,ISNULL(日別時間売上08.[客数], 0) AS [１時間帯状況-客数-08]
		,ISNULL(日別時間売上09.[客数], 0) AS [１時間帯状況-客数-09]
		,ISNULL(日別時間売上10.[客数], 0) AS [１時間帯状況-客数-10]
		,ISNULL(日別時間売上11.[客数], 0) AS [１時間帯状況-客数-11]
		,ISNULL(日別時間売上12.[客数], 0) AS [１時間帯状況-客数-12]
		,ISNULL(日別時間売上13.[客数], 0) AS [１時間帯状況-客数-13]
		,ISNULL(日別時間売上14.[客数], 0) AS [１時間帯状況-客数-14]
		,ISNULL(日別時間売上15.[客数], 0) AS [１時間帯状況-客数-15]
		,ISNULL(日別時間売上16.[客数], 0) AS [１時間帯状況-客数-16]
		,ISNULL(日別時間売上17.[客数], 0) AS [１時間帯状況-客数-17]
		,ISNULL(日別時間売上18.[客数], 0) AS [１時間帯状況-客数-18]
		,ISNULL(日別時間売上19.[客数], 0) AS [１時間帯状況-客数-19]
		,ISNULL(日別時間売上20.[客数], 0) AS [１時間帯状況-客数-20]
		,ISNULL(日別時間売上21.[客数], 0) AS [１時間帯状況-客数-21]
		,ISNULL(日別時間売上22.[客数], 0) AS [１時間帯状況-客数-22]
		,ISNULL(日別時間売上23.[客数], 0) AS [１時間帯状況-客数-23]
		,ISNULL(日別時間売上24.[客数], 0) AS [１時間帯状況-客数-24]
		,ISNULL(日別時間売上01.[シフト], 0) AS [１時間帯状況-シフト-01]
		,ISNULL(日別時間売上02.[シフト], 0) AS [１時間帯状況-シフト-02]
		,ISNULL(日別時間売上03.[シフト], 0) AS [１時間帯状況-シフト-03]
		,ISNULL(日別時間売上04.[シフト], 0) AS [１時間帯状況-シフト-04]
		,ISNULL(日別時間売上05.[シフト], 0) AS [１時間帯状況-シフト-05]
		,ISNULL(日別時間売上06.[シフト], 0) AS [１時間帯状況-シフト-06]
		,ISNULL(日別時間売上07.[シフト], 0) AS [１時間帯状況-シフト-07]
		,ISNULL(日別時間売上08.[シフト], 0) AS [１時間帯状況-シフト-08]
		,ISNULL(日別時間売上09.[シフト], 0) AS [１時間帯状況-シフト-09]
		,ISNULL(日別時間売上10.[シフト], 0) AS [１時間帯状況-シフト-10]
		,ISNULL(日別時間売上11.[シフト], 0) AS [１時間帯状況-シフト-11]
		,ISNULL(日別時間売上12.[シフト], 0) AS [１時間帯状況-シフト-12]
		,ISNULL(日別時間売上13.[シフト], 0) AS [１時間帯状況-シフト-13]
		,ISNULL(日別時間売上14.[シフト], 0) AS [１時間帯状況-シフト-14]
		,ISNULL(日別時間売上15.[シフト], 0) AS [１時間帯状況-シフト-15]
		,ISNULL(日別時間売上16.[シフト], 0) AS [１時間帯状況-シフト-16]
		,ISNULL(日別時間売上17.[シフト], 0) AS [１時間帯状況-シフト-17]
		,ISNULL(日別時間売上18.[シフト], 0) AS [１時間帯状況-シフト-18]
		,ISNULL(日別時間売上19.[シフト], 0) AS [１時間帯状況-シフト-19]
		,ISNULL(日別時間売上20.[シフト], 0) AS [１時間帯状況-シフト-20]
		,ISNULL(日別時間売上21.[シフト], 0) AS [１時間帯状況-シフト-21]
		,ISNULL(日別時間売上22.[シフト], 0) AS [１時間帯状況-シフト-22]
		,ISNULL(日別時間売上23.[シフト], 0) AS [１時間帯状況-シフト-23]
		,ISNULL(日別時間売上24.[シフト], 0) AS [１時間帯状況-シフト-24]
		,[WTA_営業日報テンポス].[２時間帯状況-時間帯-1] AS [２時間帯状況-時間帯-1]
		,[WTA_営業日報テンポス].[２時間帯状況-時間帯-2] AS [２時間帯状況-時間帯-2]
		,CASE WHEN [WTA_営業日報テンポス].[２時間帯状況-時間帯-1] IS NULL THEN NULL ELSE ISNULL(時間帯状況2_1.[売上金額], 0) END AS [２時間帯状況-売上-1]
		,CASE WHEN [WTA_営業日報テンポス].[２時間帯状況-時間帯-2] IS NULL THEN NULL ELSE ISNULL(時間帯状況2_2.[売上金額], 0) END AS [２時間帯状況-売上-2]
		,CASE WHEN [WTA_営業日報テンポス].[２時間帯状況-時間帯-1] IS NULL THEN NULL ELSE ISNULL(時間帯状況2_1.[組数], 0) END AS [２時間帯状況-組数-1]
		,CASE WHEN [WTA_営業日報テンポス].[２時間帯状況-時間帯-2] IS NULL THEN NULL ELSE ISNULL(時間帯状況2_2.[組数], 0) END AS [２時間帯状況-組数-2]
		,CASE WHEN [WTA_営業日報テンポス].[２時間帯状況-時間帯-1] IS NULL THEN NULL ELSE ISNULL(時間帯状況2_1.[客数], 0) END AS [２時間帯状況-客数-1]
		,CASE WHEN [WTA_営業日報テンポス].[２時間帯状況-時間帯-2] IS NULL THEN NULL ELSE ISNULL(時間帯状況2_2.[客数], 0) END AS [２時間帯状況-客数-2]
		,CASE WHEN [WTA_営業日報テンポス].[２時間帯状況-時間帯-1] IS NULL THEN NULL ELSE ISNULL(時間帯状況2_1.[シフト], 0) END AS [２時間帯状況-シフト-1]
		,CASE WHEN [WTA_営業日報テンポス].[２時間帯状況-時間帯-2] IS NULL THEN NULL ELSE ISNULL(時間帯状況2_2.[シフト], 0) END AS [２時間帯状況-シフト-2]
		,[WTA_営業日報テンポス].[５時間帯状況-時間帯-1] AS [５時間帯状況-時間帯-1]
		,[WTA_営業日報テンポス].[５時間帯状況-時間帯-2] AS [５時間帯状況-時間帯-2]
		,[WTA_営業日報テンポス].[５時間帯状況-時間帯-3] AS [５時間帯状況-時間帯-3]
		,[WTA_営業日報テンポス].[５時間帯状況-時間帯-4] AS [５時間帯状況-時間帯-4]
		,[WTA_営業日報テンポス].[５時間帯状況-時間帯-5] AS [５時間帯状況-時間帯-5]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-1] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_1.[売上金額], 0) END AS [５時間帯状況-売上-1]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-2] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_2.[売上金額], 0) END AS [５時間帯状況-売上-2]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-3] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_3.[売上金額], 0) END AS [５時間帯状況-売上-3]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-4] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_4.[売上金額], 0) END AS [５時間帯状況-売上-4]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-5] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_5.[売上金額], 0) END AS [５時間帯状況-売上-5]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-1] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_1.[組数], 0) END AS [５時間帯状況-組数-1]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-2] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_2.[組数], 0) END AS [５時間帯状況-組数-2]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-3] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_3.[組数], 0) END AS [５時間帯状況-組数-3]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-4] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_4.[組数], 0) END AS [５時間帯状況-組数-4]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-5] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_5.[組数], 0) END AS [５時間帯状況-組数-5]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-1] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_1.[客数], 0) END AS [５時間帯状況-客数-1]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-2] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_2.[客数], 0) END AS [５時間帯状況-客数-2]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-3] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_3.[客数], 0) END AS [５時間帯状況-客数-3]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-4] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_4.[客数], 0) END AS [５時間帯状況-客数-4]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-5] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_5.[客数], 0) END AS [５時間帯状況-客数-5]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-1] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_1.[シフト], 0) END AS [５時間帯状況-シフト-1]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-2] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_2.[シフト], 0) END AS [５時間帯状況-シフト-2]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-3] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_3.[シフト], 0) END AS [５時間帯状況-シフト-3]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-4] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_4.[シフト], 0) END AS [５時間帯状況-シフト-4]
		,CASE WHEN [WTA_営業日報テンポス].[５時間帯状況-時間帯-5] IS NULL THEN NULL ELSE ISNULL(時間帯状況5_5.[シフト], 0) END AS [５時間帯状況-シフト-5]
		,CASE WHEN メニュー部門01.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE '(' + CAST(メニュー部門01.[ﾒﾆｭｰ部門CD] AS VARCHAR) + ')' + メニュー部門01.[ﾒﾆｭｰ部門名称] END AS [メニュー部門別状況-部門名-1]
		,CASE WHEN メニュー部門02.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE '(' + CAST(メニュー部門02.[ﾒﾆｭｰ部門CD] AS VARCHAR) + ')' + メニュー部門02.[ﾒﾆｭｰ部門名称] END AS [メニュー部門別状況-部門名-2]
		,CASE WHEN メニュー部門03.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE '(' + CAST(メニュー部門03.[ﾒﾆｭｰ部門CD] AS VARCHAR) + ')' + メニュー部門03.[ﾒﾆｭｰ部門名称] END AS [メニュー部門別状況-部門名-3]
		,CASE WHEN メニュー部門04.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE '(' + CAST(メニュー部門04.[ﾒﾆｭｰ部門CD] AS VARCHAR) + ')' + メニュー部門04.[ﾒﾆｭｰ部門名称] END AS [メニュー部門別状況-部門名-4]
		,CASE WHEN メニュー部門05.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE '(' + CAST(メニュー部門05.[ﾒﾆｭｰ部門CD] AS VARCHAR) + ')' + メニュー部門05.[ﾒﾆｭｰ部門名称] END AS [メニュー部門別状況-部門名-5]
		,CASE WHEN メニュー部門06.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE '(' + CAST(メニュー部門06.[ﾒﾆｭｰ部門CD] AS VARCHAR) + ')' + メニュー部門06.[ﾒﾆｭｰ部門名称] END AS [メニュー部門別状況-部門名-6]
		,CASE WHEN メニュー部門07.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE '(' + CAST(メニュー部門07.[ﾒﾆｭｰ部門CD] AS VARCHAR) + ')' + メニュー部門07.[ﾒﾆｭｰ部門名称] END AS [メニュー部門別状況-部門名-7]
		,CASE WHEN メニュー部門08.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE '(' + CAST(メニュー部門08.[ﾒﾆｭｰ部門CD] AS VARCHAR) + ')' + メニュー部門08.[ﾒﾆｭｰ部門名称] END AS [メニュー部門別状況-部門名-8]
		,CASE WHEN メニュー部門01.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門01.[金額],0) END AS [メニュー部門別状況-売上-1]
		,CASE WHEN メニュー部門02.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門02.[金額],0) END AS [メニュー部門別状況-売上-2]
		,CASE WHEN メニュー部門03.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門03.[金額],0) END AS [メニュー部門別状況-売上-3]
		,CASE WHEN メニュー部門04.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門04.[金額],0) END AS [メニュー部門別状況-売上-4]
		,CASE WHEN メニュー部門05.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門05.[金額],0) END AS [メニュー部門別状況-売上-5]
		,CASE WHEN メニュー部門06.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門06.[金額],0) END AS [メニュー部門別状況-売上-6]
		,CASE WHEN メニュー部門07.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門07.[金額],0) END AS [メニュー部門別状況-売上-7]
		,CASE WHEN メニュー部門08.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門08.[金額],0) END AS [メニュー部門別状況-売上-8]
		,CASE WHEN メニュー部門01.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門01.[数量],0) END AS [メニュー部門別状況-食数-1]
		,CASE WHEN メニュー部門02.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門02.[数量],0) END AS [メニュー部門別状況-食数-2]
		,CASE WHEN メニュー部門03.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門03.[数量],0) END AS [メニュー部門別状況-食数-3]
		,CASE WHEN メニュー部門04.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門04.[数量],0) END AS [メニュー部門別状況-食数-4]
		,CASE WHEN メニュー部門05.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門05.[数量],0) END AS [メニュー部門別状況-食数-5]
		,CASE WHEN メニュー部門06.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門06.[数量],0) END AS [メニュー部門別状況-食数-6]
		,CASE WHEN メニュー部門07.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門07.[数量],0) END AS [メニュー部門別状況-食数-7]
		,CASE WHEN メニュー部門08.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門08.[数量],0) END AS [メニュー部門別状況-食数-8]
		,CASE WHEN メニュー部門01.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門01.[原価],0) END AS [メニュー部門別状況-原価-1]
		,CASE WHEN メニュー部門02.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門02.[原価],0) END AS [メニュー部門別状況-原価-2]
		,CASE WHEN メニュー部門03.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門03.[原価],0) END AS [メニュー部門別状況-原価-3]
		,CASE WHEN メニュー部門04.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門04.[原価],0) END AS [メニュー部門別状況-原価-4]
		,CASE WHEN メニュー部門05.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門05.[原価],0) END AS [メニュー部門別状況-原価-5]
		,CASE WHEN メニュー部門06.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門06.[原価],0) END AS [メニュー部門別状況-原価-6]
		,CASE WHEN メニュー部門07.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門07.[原価],0) END AS [メニュー部門別状況-原価-7]
		,CASE WHEN メニュー部門08.[ﾒﾆｭｰ部門CD] IS NULL THEN NULL ELSE ISNULL(メニュー部門08.[原価],0) END AS [メニュー部門別状況-原価-8]
		,ISNULL(メニュー部門合計.件数,0) AS [メニュー部門別状況-件数]
		,ISNULL(メニュー部門合計.金額,0) AS [メニュー部門別状況-売上-合計]
		,ISNULL(メニュー部門合計.数量,0) AS [メニュー部門別状況-食数-合計]
		,ISNULL(メニュー部門合計.原価,0) AS [メニュー部門別状況-原価-合計]
		,原材料小口01.[表示用名称] AS [原材料小口-仕入名称-01]
		,原材料小口02.[表示用名称] AS [原材料小口-仕入名称-02]
		,原材料小口03.[表示用名称] AS [原材料小口-仕入名称-03]
		,原材料小口04.[表示用名称] AS [原材料小口-仕入名称-04]
		,原材料小口05.[表示用名称] AS [原材料小口-仕入名称-05]
		,原材料小口06.[表示用名称] AS [原材料小口-仕入名称-06]
		,原材料小口07.[表示用名称] AS [原材料小口-仕入名称-07]
		,原材料小口08.[表示用名称] AS [原材料小口-仕入名称-08]
		,原材料小口09.[表示用名称] AS [原材料小口-仕入名称-09]
		,原材料小口10.[表示用名称] AS [原材料小口-仕入名称-10]
		,原材料小口11.[表示用名称] AS [原材料小口-仕入名称-11]
		,原材料小口12.[表示用名称] AS [原材料小口-仕入名称-12]
		,原材料小口13.[表示用名称] AS [原材料小口-仕入名称-13]
		,原材料小口14.[表示用名称] AS [原材料小口-仕入名称-14]
		,CASE WHEN 原材料小口01.[キーCD] IS NULL THEN NULL ELSE ISNULL(原材料小口01.[金額], 0) END AS [原材料小口-仕入金額-01]
		,CASE WHEN 原材料小口02.[キーCD] IS NULL THEN NULL ELSE ISNULL(原材料小口02.[金額], 0) END AS [原材料小口-仕入金額-02]
		,CASE WHEN 原材料小口03.[キーCD] IS NULL THEN NULL ELSE ISNULL(原材料小口03.[金額], 0) END AS [原材料小口-仕入金額-03]
		,CASE WHEN 原材料小口04.[キーCD] IS NULL THEN NULL ELSE ISNULL(原材料小口04.[金額], 0) END AS [原材料小口-仕入金額-04]
		,CASE WHEN 原材料小口05.[キーCD] IS NULL THEN NULL ELSE ISNULL(原材料小口05.[金額], 0) END AS [原材料小口-仕入金額-05]
		,CASE WHEN 原材料小口06.[キーCD] IS NULL THEN NULL ELSE ISNULL(原材料小口06.[金額], 0) END AS [原材料小口-仕入金額-06]
		,CASE WHEN 原材料小口07.[キーCD] IS NULL THEN NULL ELSE ISNULL(原材料小口07.[金額], 0) END AS [原材料小口-仕入金額-07]
		,CASE WHEN 原材料小口08.[キーCD] IS NULL THEN NULL ELSE ISNULL(原材料小口08.[金額], 0) END AS [原材料小口-仕入金額-08]
		,CASE WHEN 原材料小口09.[キーCD] IS NULL THEN NULL ELSE ISNULL(原材料小口09.[金額], 0) END AS [原材料小口-仕入金額-09]
		,CASE WHEN 原材料小口10.[キーCD] IS NULL THEN NULL ELSE ISNULL(原材料小口10.[金額], 0) END AS [原材料小口-仕入金額-10]
		,CASE WHEN 原材料小口11.[キーCD] IS NULL THEN NULL ELSE ISNULL(原材料小口11.[金額], 0) END AS [原材料小口-仕入金額-11]
		,CASE WHEN 原材料小口12.[キーCD] IS NULL THEN NULL ELSE ISNULL(原材料小口12.[金額], 0) END AS [原材料小口-仕入金額-12]
		,CASE WHEN 原材料小口13.[キーCD] IS NULL THEN NULL ELSE ISNULL(原材料小口13.[金額], 0) END AS [原材料小口-仕入金額-13]
		,CASE WHEN 原材料小口14.[キーCD] IS NULL THEN NULL ELSE ISNULL(原材料小口14.[金額], 0) END AS [原材料小口-仕入金額-14]
		,ISNULL(原材料小口合計.[件数], 0) AS [原材料小口-件数]
		,ISNULL(原材料小口合計.[金額], 0) AS [原材料小口-仕入金額-合計]
		,ISNULL([WTA_営業日報テンポス].[原材料小口-仕入累計-合計],0) AS [原材料小口-仕入累計-合計]
		,経費小口01.[表示用名称] AS [経費小口-経費名称-01]
		,経費小口02.[表示用名称] AS [経費小口-経費名称-02]
		,経費小口03.[表示用名称] AS [経費小口-経費名称-03]
		,経費小口04.[表示用名称] AS [経費小口-経費名称-04]
		,経費小口05.[表示用名称] AS [経費小口-経費名称-05]
		,経費小口06.[表示用名称] AS [経費小口-経費名称-06]
		,経費小口07.[表示用名称] AS [経費小口-経費名称-07]
		,経費小口08.[表示用名称] AS [経費小口-経費名称-08]
		,経費小口09.[表示用名称] AS [経費小口-経費名称-09]
		,経費小口10.[表示用名称] AS [経費小口-経費名称-10]
		,経費小口11.[表示用名称] AS [経費小口-経費名称-11]
		,経費小口12.[表示用名称] AS [経費小口-経費名称-12]
		,経費小口13.[表示用名称] AS [経費小口-経費名称-13]
		,経費小口14.[表示用名称] AS [経費小口-経費名称-14]
		,CASE WHEN 経費小口01.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費小口01.[金額], 0) END AS [経費小口-経費金額-01]
		,CASE WHEN 経費小口02.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費小口02.[金額], 0) END AS [経費小口-経費金額-02]
		,CASE WHEN 経費小口03.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費小口03.[金額], 0) END AS [経費小口-経費金額-03]
		,CASE WHEN 経費小口04.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費小口04.[金額], 0) END AS [経費小口-経費金額-04]
		,CASE WHEN 経費小口05.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費小口05.[金額], 0) END AS [経費小口-経費金額-05]
		,CASE WHEN 経費小口06.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費小口06.[金額], 0) END AS [経費小口-経費金額-06]
		,CASE WHEN 経費小口07.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費小口07.[金額], 0) END AS [経費小口-経費金額-07]
		,CASE WHEN 経費小口08.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費小口08.[金額], 0) END AS [経費小口-経費金額-08]
		,CASE WHEN 経費小口09.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費小口09.[金額], 0) END AS [経費小口-経費金額-09]
		,CASE WHEN 経費小口10.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費小口10.[金額], 0) END AS [経費小口-経費金額-10]
		,CASE WHEN 経費小口11.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費小口11.[金額], 0) END AS [経費小口-経費金額-11]
		,CASE WHEN 経費小口12.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費小口12.[金額], 0) END AS [経費小口-経費金額-12]
		,CASE WHEN 経費小口13.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費小口13.[金額], 0) END AS [経費小口-経費金額-13]
		,CASE WHEN 経費小口14.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費小口14.[金額], 0) END AS [経費小口-経費金額-14]
		,ISNULL(経費小口合計.[件数], 0) AS [経費小口-件数]
		,ISNULL(経費小口合計.[金額], 0) AS [経費小口-経費金額-合計]
		,仕入明細01.[表示用名称] AS [仕入明細-仕入先-01]
		,仕入明細02.[表示用名称] AS [仕入明細-仕入先-02]
		,仕入明細03.[表示用名称] AS [仕入明細-仕入先-03]
		,仕入明細04.[表示用名称] AS [仕入明細-仕入先-04]
		,仕入明細05.[表示用名称] AS [仕入明細-仕入先-05]
		,仕入明細06.[表示用名称] AS [仕入明細-仕入先-06]
		,仕入明細07.[表示用名称] AS [仕入明細-仕入先-07]
		,仕入明細08.[表示用名称] AS [仕入明細-仕入先-08]
		,仕入明細09.[表示用名称] AS [仕入明細-仕入先-09]
		,仕入明細10.[表示用名称] AS [仕入明細-仕入先-10]
		,仕入明細11.[表示用名称] AS [仕入明細-仕入先-11]
		,仕入明細12.[表示用名称] AS [仕入明細-仕入先-12]
		,仕入明細13.[表示用名称] AS [仕入明細-仕入先-13]
		,仕入明細14.[表示用名称] AS [仕入明細-仕入先-14]
		,CASE WHEN 仕入明細01.[キーCD] IS NULL THEN NULL ELSE 仕入明細01.[金額] END AS [仕入明細-金額-01]
		,CASE WHEN 仕入明細02.[キーCD] IS NULL THEN NULL ELSE 仕入明細02.[金額] END AS [仕入明細-金額-02]
		,CASE WHEN 仕入明細03.[キーCD] IS NULL THEN NULL ELSE 仕入明細03.[金額] END AS [仕入明細-金額-03]
		,CASE WHEN 仕入明細04.[キーCD] IS NULL THEN NULL ELSE 仕入明細04.[金額] END AS [仕入明細-金額-04]
		,CASE WHEN 仕入明細05.[キーCD] IS NULL THEN NULL ELSE 仕入明細05.[金額] END AS [仕入明細-金額-05]
		,CASE WHEN 仕入明細06.[キーCD] IS NULL THEN NULL ELSE 仕入明細06.[金額] END AS [仕入明細-金額-06]
		,CASE WHEN 仕入明細07.[キーCD] IS NULL THEN NULL ELSE 仕入明細07.[金額] END AS [仕入明細-金額-07]
		,CASE WHEN 仕入明細08.[キーCD] IS NULL THEN NULL ELSE 仕入明細08.[金額] END AS [仕入明細-金額-08]
		,CASE WHEN 仕入明細09.[キーCD] IS NULL THEN NULL ELSE 仕入明細09.[金額] END AS [仕入明細-金額-09]
		,CASE WHEN 仕入明細10.[キーCD] IS NULL THEN NULL ELSE 仕入明細10.[金額] END AS [仕入明細-金額-10]
		,CASE WHEN 仕入明細11.[キーCD] IS NULL THEN NULL ELSE 仕入明細11.[金額] END AS [仕入明細-金額-11]
		,CASE WHEN 仕入明細12.[キーCD] IS NULL THEN NULL ELSE 仕入明細12.[金額] END AS [仕入明細-金額-12]
		,CASE WHEN 仕入明細13.[キーCD] IS NULL THEN NULL ELSE 仕入明細13.[金額] END AS [仕入明細-金額-13]
		,CASE WHEN 仕入明細14.[キーCD] IS NULL THEN NULL ELSE 仕入明細14.[金額] END AS [仕入明細-金額-14]
		,CASE WHEN 仕入明細01.[キーCD] IS NULL THEN NULL ELSE ISNULL(仕入明細01.[累計], 0) END AS [仕入明細-累計-01]
		,CASE WHEN 仕入明細02.[キーCD] IS NULL THEN NULL ELSE ISNULL(仕入明細02.[累計], 0) END AS [仕入明細-累計-02]
		,CASE WHEN 仕入明細03.[キーCD] IS NULL THEN NULL ELSE ISNULL(仕入明細03.[累計], 0) END AS [仕入明細-累計-03]
		,CASE WHEN 仕入明細04.[キーCD] IS NULL THEN NULL ELSE ISNULL(仕入明細04.[累計], 0) END AS [仕入明細-累計-04]
		,CASE WHEN 仕入明細05.[キーCD] IS NULL THEN NULL ELSE ISNULL(仕入明細05.[累計], 0) END AS [仕入明細-累計-05]
		,CASE WHEN 仕入明細06.[キーCD] IS NULL THEN NULL ELSE ISNULL(仕入明細06.[累計], 0) END AS [仕入明細-累計-06]
		,CASE WHEN 仕入明細07.[キーCD] IS NULL THEN NULL ELSE ISNULL(仕入明細07.[累計], 0) END AS [仕入明細-累計-07]
		,CASE WHEN 仕入明細08.[キーCD] IS NULL THEN NULL ELSE ISNULL(仕入明細08.[累計], 0) END AS [仕入明細-累計-08]
		,CASE WHEN 仕入明細09.[キーCD] IS NULL THEN NULL ELSE ISNULL(仕入明細09.[累計], 0) END AS [仕入明細-累計-09]
		,CASE WHEN 仕入明細10.[キーCD] IS NULL THEN NULL ELSE ISNULL(仕入明細10.[累計], 0) END AS [仕入明細-累計-10]
		,CASE WHEN 仕入明細11.[キーCD] IS NULL THEN NULL ELSE ISNULL(仕入明細11.[累計], 0) END AS [仕入明細-累計-11]
		,CASE WHEN 仕入明細12.[キーCD] IS NULL THEN NULL ELSE ISNULL(仕入明細12.[累計], 0) END AS [仕入明細-累計-12]
		,CASE WHEN 仕入明細13.[キーCD] IS NULL THEN NULL ELSE ISNULL(仕入明細13.[累計], 0) END AS [仕入明細-累計-13]
		,CASE WHEN 仕入明細14.[キーCD] IS NULL THEN NULL ELSE ISNULL(仕入明細14.[累計], 0) END AS [仕入明細-累計-14]
		,ISNULL(仕入明細合計.[件数], 0) AS [仕入明細-件数]
		,ISNULL(仕入明細合計.[金額], 0) AS [仕入明細-金額-合計]
		,ISNULL(仕入明細合計.[累計], 0) AS [仕入明細-累計-合計]
		,経費明細01.[表示用名称] AS [経費明細-仕入先-01]
		,経費明細02.[表示用名称] AS [経費明細-仕入先-02]
		,経費明細03.[表示用名称] AS [経費明細-仕入先-03]
		,経費明細04.[表示用名称] AS [経費明細-仕入先-04]
		,経費明細05.[表示用名称] AS [経費明細-仕入先-05]
		,経費明細06.[表示用名称] AS [経費明細-仕入先-06]
		,経費明細07.[表示用名称] AS [経費明細-仕入先-07]
		,経費明細08.[表示用名称] AS [経費明細-仕入先-08]
		,経費明細09.[表示用名称] AS [経費明細-仕入先-09]
		,経費明細10.[表示用名称] AS [経費明細-仕入先-10]
		,経費明細11.[表示用名称] AS [経費明細-仕入先-11]
		,経費明細12.[表示用名称] AS [経費明細-仕入先-12]
		,経費明細13.[表示用名称] AS [経費明細-仕入先-13]
		,経費明細14.[表示用名称] AS [経費明細-仕入先-14]
		,CASE WHEN 経費明細01.[キーCD] IS NULL THEN NULL ELSE 経費明細01.[金額] END AS [経費明細-金額-01]
		,CASE WHEN 経費明細02.[キーCD] IS NULL THEN NULL ELSE 経費明細02.[金額] END AS [経費明細-金額-02]
		,CASE WHEN 経費明細03.[キーCD] IS NULL THEN NULL ELSE 経費明細03.[金額] END AS [経費明細-金額-03]
		,CASE WHEN 経費明細04.[キーCD] IS NULL THEN NULL ELSE 経費明細04.[金額] END AS [経費明細-金額-04]
		,CASE WHEN 経費明細05.[キーCD] IS NULL THEN NULL ELSE 経費明細05.[金額] END AS [経費明細-金額-05]
		,CASE WHEN 経費明細06.[キーCD] IS NULL THEN NULL ELSE 経費明細06.[金額] END AS [経費明細-金額-06]
		,CASE WHEN 経費明細07.[キーCD] IS NULL THEN NULL ELSE 経費明細07.[金額] END AS [経費明細-金額-07]
		,CASE WHEN 経費明細08.[キーCD] IS NULL THEN NULL ELSE 経費明細08.[金額] END AS [経費明細-金額-08]
		,CASE WHEN 経費明細09.[キーCD] IS NULL THEN NULL ELSE 経費明細09.[金額] END AS [経費明細-金額-09]
		,CASE WHEN 経費明細10.[キーCD] IS NULL THEN NULL ELSE 経費明細10.[金額] END AS [経費明細-金額-10]
		,CASE WHEN 経費明細11.[キーCD] IS NULL THEN NULL ELSE 経費明細11.[金額] END AS [経費明細-金額-11]
		,CASE WHEN 経費明細12.[キーCD] IS NULL THEN NULL ELSE 経費明細12.[金額] END AS [経費明細-金額-12]
		,CASE WHEN 経費明細13.[キーCD] IS NULL THEN NULL ELSE 経費明細13.[金額] END AS [経費明細-金額-13]
		,CASE WHEN 経費明細14.[キーCD] IS NULL THEN NULL ELSE 経費明細14.[金額] END AS [経費明細-金額-14]
		,CASE WHEN 経費明細01.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費明細01.[累計], 0) END AS [経費明細-累計-01]
		,CASE WHEN 経費明細02.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費明細02.[累計], 0) END AS [経費明細-累計-02]
		,CASE WHEN 経費明細03.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費明細03.[累計], 0) END AS [経費明細-累計-03]
		,CASE WHEN 経費明細04.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費明細04.[累計], 0) END AS [経費明細-累計-04]
		,CASE WHEN 経費明細05.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費明細05.[累計], 0) END AS [経費明細-累計-05]
		,CASE WHEN 経費明細06.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費明細06.[累計], 0) END AS [経費明細-累計-06]
		,CASE WHEN 経費明細07.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費明細07.[累計], 0) END AS [経費明細-累計-07]
		,CASE WHEN 経費明細08.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費明細08.[累計], 0) END AS [経費明細-累計-08]
		,CASE WHEN 経費明細09.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費明細09.[累計], 0) END AS [経費明細-累計-09]
		,CASE WHEN 経費明細10.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費明細10.[累計], 0) END AS [経費明細-累計-10]
		,CASE WHEN 経費明細11.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費明細11.[累計], 0) END AS [経費明細-累計-11]
		,CASE WHEN 経費明細12.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費明細12.[累計], 0) END AS [経費明細-累計-12]
		,CASE WHEN 経費明細13.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費明細13.[累計], 0) END AS [経費明細-累計-13]
		,CASE WHEN 経費明細14.[キーCD] IS NULL THEN NULL ELSE ISNULL(経費明細14.[累計], 0) END AS [経費明細-累計-14]
		,ISNULL(経費明細合計.[件数], 0) AS [経費明細-件数]
		,ISNULL(経費明細合計.[金額], 0) AS [経費明細-金額-合計]
		,ISNULL(経費明細合計.[累計], 0) AS [経費明細-累計-合計]
		,販促明細01.[表示用名称] AS [販促明細-仕入先-01]
		,販促明細02.[表示用名称] AS [販促明細-仕入先-02]
		,販促明細03.[表示用名称] AS [販促明細-仕入先-03]
		,販促明細04.[表示用名称] AS [販促明細-仕入先-04]
		,販促明細05.[表示用名称] AS [販促明細-仕入先-05]
		,販促明細06.[表示用名称] AS [販促明細-仕入先-06]
		,販促明細07.[表示用名称] AS [販促明細-仕入先-07]
		,販促明細08.[表示用名称] AS [販促明細-仕入先-08]
		,販促明細09.[表示用名称] AS [販促明細-仕入先-09]
		,販促明細10.[表示用名称] AS [販促明細-仕入先-10]
		,販促明細11.[表示用名称] AS [販促明細-仕入先-11]
		,販促明細12.[表示用名称] AS [販促明細-仕入先-12]
		,販促明細13.[表示用名称] AS [販促明細-仕入先-13]
		,販促明細14.[表示用名称] AS [販促明細-仕入先-14]
		,CASE WHEN 販促明細01.[キーCD] IS NULL THEN NULL ELSE 販促明細01.[数量] END AS [販促明細-数-01]
		,CASE WHEN 販促明細02.[キーCD] IS NULL THEN NULL ELSE 販促明細02.[数量] END AS [販促明細-数-02]
		,CASE WHEN 販促明細03.[キーCD] IS NULL THEN NULL ELSE 販促明細03.[数量] END AS [販促明細-数-03]
		,CASE WHEN 販促明細04.[キーCD] IS NULL THEN NULL ELSE 販促明細04.[数量] END AS [販促明細-数-04]
		,CASE WHEN 販促明細05.[キーCD] IS NULL THEN NULL ELSE 販促明細05.[数量] END AS [販促明細-数-05]
		,CASE WHEN 販促明細06.[キーCD] IS NULL THEN NULL ELSE 販促明細06.[数量] END AS [販促明細-数-06]
		,CASE WHEN 販促明細07.[キーCD] IS NULL THEN NULL ELSE 販促明細07.[数量] END AS [販促明細-数-07]
		,CASE WHEN 販促明細08.[キーCD] IS NULL THEN NULL ELSE 販促明細08.[数量] END AS [販促明細-数-08]
		,CASE WHEN 販促明細09.[キーCD] IS NULL THEN NULL ELSE 販促明細09.[数量] END AS [販促明細-数-09]
		,CASE WHEN 販促明細10.[キーCD] IS NULL THEN NULL ELSE 販促明細10.[数量] END AS [販促明細-数-10]
		,CASE WHEN 販促明細11.[キーCD] IS NULL THEN NULL ELSE 販促明細11.[数量] END AS [販促明細-数-11]
		,CASE WHEN 販促明細12.[キーCD] IS NULL THEN NULL ELSE 販促明細12.[数量] END AS [販促明細-数-12]
		,CASE WHEN 販促明細13.[キーCD] IS NULL THEN NULL ELSE 販促明細13.[数量] END AS [販促明細-数-13]
		,CASE WHEN 販促明細14.[キーCD] IS NULL THEN NULL ELSE 販促明細14.[数量] END AS [販促明細-数-14]
		,CASE WHEN 販促明細01.[キーCD] IS NULL THEN NULL ELSE 販促明細01.[金額] END AS [販促明細-金額-01]
		,CASE WHEN 販促明細02.[キーCD] IS NULL THEN NULL ELSE 販促明細02.[金額] END AS [販促明細-金額-02]
		,CASE WHEN 販促明細03.[キーCD] IS NULL THEN NULL ELSE 販促明細03.[金額] END AS [販促明細-金額-03]
		,CASE WHEN 販促明細04.[キーCD] IS NULL THEN NULL ELSE 販促明細04.[金額] END AS [販促明細-金額-04]
		,CASE WHEN 販促明細05.[キーCD] IS NULL THEN NULL ELSE 販促明細05.[金額] END AS [販促明細-金額-05]
		,CASE WHEN 販促明細06.[キーCD] IS NULL THEN NULL ELSE 販促明細06.[金額] END AS [販促明細-金額-06]
		,CASE WHEN 販促明細07.[キーCD] IS NULL THEN NULL ELSE 販促明細07.[金額] END AS [販促明細-金額-07]
		,CASE WHEN 販促明細08.[キーCD] IS NULL THEN NULL ELSE 販促明細08.[金額] END AS [販促明細-金額-08]
		,CASE WHEN 販促明細09.[キーCD] IS NULL THEN NULL ELSE 販促明細09.[金額] END AS [販促明細-金額-09]
		,CASE WHEN 販促明細10.[キーCD] IS NULL THEN NULL ELSE 販促明細10.[金額] END AS [販促明細-金額-10]
		,CASE WHEN 販促明細11.[キーCD] IS NULL THEN NULL ELSE 販促明細11.[金額] END AS [販促明細-金額-11]
		,CASE WHEN 販促明細12.[キーCD] IS NULL THEN NULL ELSE 販促明細12.[金額] END AS [販促明細-金額-12]
		,CASE WHEN 販促明細13.[キーCD] IS NULL THEN NULL ELSE 販促明細13.[金額] END AS [販促明細-金額-13]
		,CASE WHEN 販促明細14.[キーCD] IS NULL THEN NULL ELSE 販促明細14.[金額] END AS [販促明細-金額-14]
		,CASE WHEN 販促明細01.[キーCD] IS NULL THEN NULL ELSE ISNULL(販促明細01.[累計], 0) END AS [販促明細-累計-01]
		,CASE WHEN 販促明細02.[キーCD] IS NULL THEN NULL ELSE ISNULL(販促明細02.[累計], 0) END AS [販促明細-累計-02]
		,CASE WHEN 販促明細03.[キーCD] IS NULL THEN NULL ELSE ISNULL(販促明細03.[累計], 0) END AS [販促明細-累計-03]
		,CASE WHEN 販促明細04.[キーCD] IS NULL THEN NULL ELSE ISNULL(販促明細04.[累計], 0) END AS [販促明細-累計-04]
		,CASE WHEN 販促明細05.[キーCD] IS NULL THEN NULL ELSE ISNULL(販促明細05.[累計], 0) END AS [販促明細-累計-05]
		,CASE WHEN 販促明細06.[キーCD] IS NULL THEN NULL ELSE ISNULL(販促明細06.[累計], 0) END AS [販促明細-累計-06]
		,CASE WHEN 販促明細07.[キーCD] IS NULL THEN NULL ELSE ISNULL(販促明細07.[累計], 0) END AS [販促明細-累計-07]
		,CASE WHEN 販促明細08.[キーCD] IS NULL THEN NULL ELSE ISNULL(販促明細08.[累計], 0) END AS [販促明細-累計-08]
		,CASE WHEN 販促明細09.[キーCD] IS NULL THEN NULL ELSE ISNULL(販促明細09.[累計], 0) END AS [販促明細-累計-09]
		,CASE WHEN 販促明細10.[キーCD] IS NULL THEN NULL ELSE ISNULL(販促明細10.[累計], 0) END AS [販促明細-累計-10]
		,CASE WHEN 販促明細11.[キーCD] IS NULL THEN NULL ELSE ISNULL(販促明細11.[累計], 0) END AS [販促明細-累計-11]
		,CASE WHEN 販促明細12.[キーCD] IS NULL THEN NULL ELSE ISNULL(販促明細12.[累計], 0) END AS [販促明細-累計-12]
		,CASE WHEN 販促明細13.[キーCD] IS NULL THEN NULL ELSE ISNULL(販促明細13.[累計], 0) END AS [販促明細-累計-13]
		,CASE WHEN 販促明細14.[キーCD] IS NULL THEN NULL ELSE ISNULL(販促明細14.[累計], 0) END AS [販促明細-累計-14]
		,ISNULL(販促明細合計.[件数], 0) AS [販促明細-件数]
		,ISNULL(販促明細合計.[数量], 0) AS [販促明細-数-合計]
		,ISNULL(販促明細合計.[金額], 0) AS [販促明細-金額-合計]
		,ISNULL(販促明細合計.[累計], 0) AS [販促明細-累計-合計]
		,ISNULL([WTA_営業日報テンポス].[勤怠-社員労働時間], 0) AS [勤怠-社員労働時間]
		,ISNULL([WTA_営業日報テンポス].[勤怠-社員人件費], 0) AS [勤怠-社員人件費]
		,ISNULL([WTA_営業日報テンポス].[勤怠-PA労働時間], 0) AS [勤怠-PA労働時間]
		,ISNULL([WTA_営業日報テンポス].[勤怠-PA人件費], 0) AS [勤怠-PA人件費]
		,ISNULL([WTA_営業日報テンポス].[勤怠累計-総労働時間], 0) AS [勤怠-累計総労働時間]
		,ISNULL([WTA_営業日報テンポス].[勤怠累計-総人件費], 0) AS [勤怠-累計総人件費]
		,ISNULL([WTA_営業日報テンポス].[日別-釣銭額], 0) AS [レジレポート-釣銭額]
		,ISNULL([WTA_営業日報テンポス].[日別-計算現金有高], 0) AS [レジレポート-計算現金有高]
		,ISNULL([WTA_営業日報テンポス].[日別-現在金有高], 0) AS [レジレポート-現在金有高]
		,ISNULL([WTA_営業日報テンポス].[日別-金券], 0) AS [レジレポート-金券]
		,ISNULL([WTA_営業日報テンポス].[日別-過不足], 0) AS [レジレポート-過不足]
		,ISNULL([WTA_営業日報テンポス].[日別-翌日釣銭額], 0) AS [レジレポート-翌日釣銭額]
		,ISNULL([WTA_営業日報テンポス].[日別-銀行預入額], 0) AS [レジレポート-銀行預入額]
		,ISNULL([WTA_営業日報テンポス].[仕入原価-算出方法], 0) AS [仕入原価-算出方法]
		,ISNULL([WTA_営業日報テンポス].[棚卸算出-日計-原価], 0) AS [棚卸算出-日計-原価]
		,ISNULL([WTA_営業日報テンポス].[棚卸算出-累計-原価], 0) AS [棚卸算出-累計-原価]
		,[WTA_営業日報基本].[店長コメント] AS [コメント]
	FROM [WTA_営業日報基本] WITH(NOLOCK)
	LEFT JOIN [WTA_営業日報テンポス] WITH(NOLOCK)
	  ON [WTA_営業日報テンポス].[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
	 AND [WTA_営業日報テンポス].[作成日時] = [WTA_営業日報基本].[作成日時]
	 AND [WTA_営業日報テンポス].[企業CD] = [WTA_営業日報基本].[企業CD]
	 AND [WTA_営業日報テンポス].[店舗CD] = [WTA_営業日報基本].[店舗CD]
	--１時間帯状況
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上01 WITH(NOLOCK) ON 日別時間売上01.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上01.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上01.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上01.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上01.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-01]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上02 WITH(NOLOCK) ON 日別時間売上02.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上02.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上02.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上02.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上02.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-02]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上03 WITH(NOLOCK) ON 日別時間売上03.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上03.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上03.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上03.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上03.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-03]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上04 WITH(NOLOCK) ON 日別時間売上04.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上04.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上04.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上04.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上04.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-04]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上05 WITH(NOLOCK) ON 日別時間売上05.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上05.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上05.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上05.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上05.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-05]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上06 WITH(NOLOCK) ON 日別時間売上06.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上06.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上06.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上06.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上06.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-06]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上07 WITH(NOLOCK) ON 日別時間売上07.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上07.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上07.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上07.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上07.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-07]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上08 WITH(NOLOCK) ON 日別時間売上08.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上08.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上08.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上08.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上08.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-08]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上09 WITH(NOLOCK) ON 日別時間売上09.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上09.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上09.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上09.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上09.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-09]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上10 WITH(NOLOCK) ON 日別時間売上10.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上10.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上10.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上10.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上10.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-10]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上11 WITH(NOLOCK) ON 日別時間売上11.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上11.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上11.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上11.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上11.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-11]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上12 WITH(NOLOCK) ON 日別時間売上12.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上12.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上12.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上12.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上12.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-12]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上13 WITH(NOLOCK) ON 日別時間売上13.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上13.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上13.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上13.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上13.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-13]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上14 WITH(NOLOCK) ON 日別時間売上14.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上14.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上14.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上14.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上14.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-14]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上15 WITH(NOLOCK) ON 日別時間売上15.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上15.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上15.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上15.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上15.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-15]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上16 WITH(NOLOCK) ON 日別時間売上16.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上16.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上16.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上16.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上16.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-16]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上17 WITH(NOLOCK) ON 日別時間売上17.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上17.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上17.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上17.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上17.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-17]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上18 WITH(NOLOCK) ON 日別時間売上18.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上18.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上18.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上18.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上18.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-18]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上19 WITH(NOLOCK) ON 日別時間売上19.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上19.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上19.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上19.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上19.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-19]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上20 WITH(NOLOCK) ON 日別時間売上20.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上20.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上20.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上20.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上20.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-20]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上21 WITH(NOLOCK) ON 日別時間売上21.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上21.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上21.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上21.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上21.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-21]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上22 WITH(NOLOCK) ON 日別時間売上22.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上22.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上22.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上22.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上22.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-22]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上23 WITH(NOLOCK) ON 日別時間売上23.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上23.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上23.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上23.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上23.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-23]
	LEFT JOIN [WTA_営業日報時間帯別] AS 日別時間売上24 WITH(NOLOCK) ON 日別時間売上24.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 日別時間売上24.[作成日時] = [WTA_営業日報基本].[作成日時] AND 日別時間売上24.[企業CD] = [WTA_営業日報基本].[企業CD] AND 日別時間売上24.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 日別時間売上24.[時間] = [WTA_営業日報テンポス].[１時間帯状況-時間-24]
	--２時間帯状況
	LEFT JOIN [WTA_営業日報時間帯別] AS 時間帯状況2_1 WITH(NOLOCK) ON 時間帯状況2_1.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 時間帯状況2_1.[作成日時] = [WTA_営業日報基本].[作成日時] AND 時間帯状況2_1.[企業CD] = [WTA_営業日報基本].[企業CD] AND 時間帯状況2_1.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 時間帯状況2_1.[時間] = [WTA_営業日報テンポス].[２時間帯状況-時間-1]
	LEFT JOIN [WTA_営業日報時間帯別] AS 時間帯状況2_2 WITH(NOLOCK) ON 時間帯状況2_2.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 時間帯状況2_2.[作成日時] = [WTA_営業日報基本].[作成日時] AND 時間帯状況2_2.[企業CD] = [WTA_営業日報基本].[企業CD] AND 時間帯状況2_2.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 時間帯状況2_2.[時間] = [WTA_営業日報テンポス].[２時間帯状況-時間-2]
	--５時間帯状況
	LEFT JOIN [WTA_営業日報時間帯別] AS 時間帯状況5_1 WITH(NOLOCK) ON 時間帯状況5_1.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 時間帯状況5_1.[作成日時] = [WTA_営業日報基本].[作成日時] AND 時間帯状況5_1.[企業CD] = [WTA_営業日報基本].[企業CD] AND 時間帯状況5_1.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 時間帯状況5_1.[時間] = [WTA_営業日報テンポス].[５時間帯状況-時間-1]
	LEFT JOIN [WTA_営業日報時間帯別] AS 時間帯状況5_2 WITH(NOLOCK) ON 時間帯状況5_2.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 時間帯状況5_2.[作成日時] = [WTA_営業日報基本].[作成日時] AND 時間帯状況5_2.[企業CD] = [WTA_営業日報基本].[企業CD] AND 時間帯状況5_2.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 時間帯状況5_2.[時間] = [WTA_営業日報テンポス].[５時間帯状況-時間-2]
	LEFT JOIN [WTA_営業日報時間帯別] AS 時間帯状況5_3 WITH(NOLOCK) ON 時間帯状況5_3.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 時間帯状況5_3.[作成日時] = [WTA_営業日報基本].[作成日時] AND 時間帯状況5_3.[企業CD] = [WTA_営業日報基本].[企業CD] AND 時間帯状況5_3.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 時間帯状況5_3.[時間] = [WTA_営業日報テンポス].[５時間帯状況-時間-3]
	LEFT JOIN [WTA_営業日報時間帯別] AS 時間帯状況5_4 WITH(NOLOCK) ON 時間帯状況5_4.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 時間帯状況5_4.[作成日時] = [WTA_営業日報基本].[作成日時] AND 時間帯状況5_4.[企業CD] = [WTA_営業日報基本].[企業CD] AND 時間帯状況5_4.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 時間帯状況5_4.[時間] = [WTA_営業日報テンポス].[５時間帯状況-時間-4]
	LEFT JOIN [WTA_営業日報時間帯別] AS 時間帯状況5_5 WITH(NOLOCK) ON 時間帯状況5_5.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 時間帯状況5_5.[作成日時] = [WTA_営業日報基本].[作成日時] AND 時間帯状況5_5.[企業CD] = [WTA_営業日報基本].[企業CD] AND 時間帯状況5_5.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 時間帯状況5_5.[時間] = [WTA_営業日報テンポス].[５時間帯状況-時間-5]
	--メニュー部門別状況
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門01 WITH(NOLOCK) ON メニュー部門01.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門01.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門01.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門01.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門01.[RANK] = 1
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門02 WITH(NOLOCK) ON メニュー部門02.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門02.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門02.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門02.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門02.[RANK] = 2
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門03 WITH(NOLOCK) ON メニュー部門03.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門03.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門03.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門03.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門03.[RANK] = 3
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門04 WITH(NOLOCK) ON メニュー部門04.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門04.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門04.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門04.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門04.[RANK] = 4
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門05 WITH(NOLOCK) ON メニュー部門05.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門05.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門05.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門05.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門05.[RANK] = 5
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門06 WITH(NOLOCK) ON メニュー部門06.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門06.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門06.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門06.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門06.[RANK] = 6
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門07 WITH(NOLOCK) ON メニュー部門07.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門07.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門07.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門07.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門07.[RANK] = 7
	LEFT JOIN [WTA_営業日報ﾒﾆｭｰ部門別] AS メニュー部門08 WITH(NOLOCK) ON メニュー部門08.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND メニュー部門08.[作成日時] = [WTA_営業日報基本].[作成日時] AND メニュー部門08.[企業CD] = [WTA_営業日報基本].[企業CD] AND メニュー部門08.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND メニュー部門08.[RANK] = 8
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],COUNT([ﾒﾆｭｰ部門CD]) AS 件数,SUM([金額]) AS 金額,SUM([数量]) AS 数量,SUM([原価]) AS 原価 FROM [WTA_営業日報ﾒﾆｭｰ部門別] WITH(NOLOCK) GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD]
		) AS メニュー部門合計
		 ON メニュー部門合計.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
		AND メニュー部門合計.[作成日時] = [WTA_営業日報基本].[作成日時]
		AND メニュー部門合計.[企業CD] = [WTA_営業日報基本].[企業CD]
		AND メニュー部門合計.[店舗CD] = [WTA_営業日報基本].[店舗CD]
	LEFT JOIN [WTA_営業日報個別明細] AS 原材料小口01 WITH(NOLOCK) ON 原材料小口01.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 原材料小口01.[作成日時] = [WTA_営業日報基本].[作成日時] AND 原材料小口01.[企業CD] = [WTA_営業日報基本].[企業CD] AND 原材料小口01.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 原材料小口01.[区分] = 1 AND 原材料小口01.[RANK] = 1
	LEFT JOIN [WTA_営業日報個別明細] AS 原材料小口02 WITH(NOLOCK) ON 原材料小口02.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 原材料小口02.[作成日時] = [WTA_営業日報基本].[作成日時] AND 原材料小口02.[企業CD] = [WTA_営業日報基本].[企業CD] AND 原材料小口02.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 原材料小口02.[区分] = 1 AND 原材料小口02.[RANK] = 2
	LEFT JOIN [WTA_営業日報個別明細] AS 原材料小口03 WITH(NOLOCK) ON 原材料小口03.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 原材料小口03.[作成日時] = [WTA_営業日報基本].[作成日時] AND 原材料小口03.[企業CD] = [WTA_営業日報基本].[企業CD] AND 原材料小口03.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 原材料小口03.[区分] = 1 AND 原材料小口03.[RANK] = 3
	LEFT JOIN [WTA_営業日報個別明細] AS 原材料小口04 WITH(NOLOCK) ON 原材料小口04.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 原材料小口04.[作成日時] = [WTA_営業日報基本].[作成日時] AND 原材料小口04.[企業CD] = [WTA_営業日報基本].[企業CD] AND 原材料小口04.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 原材料小口04.[区分] = 1 AND 原材料小口04.[RANK] = 4
	LEFT JOIN [WTA_営業日報個別明細] AS 原材料小口05 WITH(NOLOCK) ON 原材料小口05.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 原材料小口05.[作成日時] = [WTA_営業日報基本].[作成日時] AND 原材料小口05.[企業CD] = [WTA_営業日報基本].[企業CD] AND 原材料小口05.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 原材料小口05.[区分] = 1 AND 原材料小口05.[RANK] = 5
	LEFT JOIN [WTA_営業日報個別明細] AS 原材料小口06 WITH(NOLOCK) ON 原材料小口06.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 原材料小口06.[作成日時] = [WTA_営業日報基本].[作成日時] AND 原材料小口06.[企業CD] = [WTA_営業日報基本].[企業CD] AND 原材料小口06.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 原材料小口06.[区分] = 1 AND 原材料小口06.[RANK] = 6
	LEFT JOIN [WTA_営業日報個別明細] AS 原材料小口07 WITH(NOLOCK) ON 原材料小口07.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 原材料小口07.[作成日時] = [WTA_営業日報基本].[作成日時] AND 原材料小口07.[企業CD] = [WTA_営業日報基本].[企業CD] AND 原材料小口07.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 原材料小口07.[区分] = 1 AND 原材料小口07.[RANK] = 7
	LEFT JOIN [WTA_営業日報個別明細] AS 原材料小口08 WITH(NOLOCK) ON 原材料小口08.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 原材料小口08.[作成日時] = [WTA_営業日報基本].[作成日時] AND 原材料小口08.[企業CD] = [WTA_営業日報基本].[企業CD] AND 原材料小口08.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 原材料小口08.[区分] = 1 AND 原材料小口08.[RANK] = 8
	LEFT JOIN [WTA_営業日報個別明細] AS 原材料小口09 WITH(NOLOCK) ON 原材料小口09.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 原材料小口09.[作成日時] = [WTA_営業日報基本].[作成日時] AND 原材料小口09.[企業CD] = [WTA_営業日報基本].[企業CD] AND 原材料小口09.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 原材料小口09.[区分] = 1 AND 原材料小口09.[RANK] = 9
	LEFT JOIN [WTA_営業日報個別明細] AS 原材料小口10 WITH(NOLOCK) ON 原材料小口10.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 原材料小口10.[作成日時] = [WTA_営業日報基本].[作成日時] AND 原材料小口10.[企業CD] = [WTA_営業日報基本].[企業CD] AND 原材料小口10.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 原材料小口10.[区分] = 1 AND 原材料小口10.[RANK] = 10
	LEFT JOIN [WTA_営業日報個別明細] AS 原材料小口11 WITH(NOLOCK) ON 原材料小口11.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 原材料小口11.[作成日時] = [WTA_営業日報基本].[作成日時] AND 原材料小口11.[企業CD] = [WTA_営業日報基本].[企業CD] AND 原材料小口11.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 原材料小口11.[区分] = 1 AND 原材料小口11.[RANK] = 11
	LEFT JOIN [WTA_営業日報個別明細] AS 原材料小口12 WITH(NOLOCK) ON 原材料小口12.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 原材料小口12.[作成日時] = [WTA_営業日報基本].[作成日時] AND 原材料小口12.[企業CD] = [WTA_営業日報基本].[企業CD] AND 原材料小口12.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 原材料小口12.[区分] = 1 AND 原材料小口12.[RANK] = 12
	LEFT JOIN [WTA_営業日報個別明細] AS 原材料小口13 WITH(NOLOCK) ON 原材料小口13.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 原材料小口13.[作成日時] = [WTA_営業日報基本].[作成日時] AND 原材料小口13.[企業CD] = [WTA_営業日報基本].[企業CD] AND 原材料小口13.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 原材料小口13.[区分] = 1 AND 原材料小口13.[RANK] = 13
	LEFT JOIN [WTA_営業日報個別明細] AS 原材料小口14 WITH(NOLOCK) ON 原材料小口14.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 原材料小口14.[作成日時] = [WTA_営業日報基本].[作成日時] AND 原材料小口14.[企業CD] = [WTA_営業日報基本].[企業CD] AND 原材料小口14.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 原材料小口14.[区分] = 1 AND 原材料小口14.[RANK] = 14
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],[区分],COUNT([キーCD]) AS 件数,SUM([金額]) AS 金額 FROM [WTA_営業日報個別明細] WITH(NOLOCK) GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD],[区分]
		) AS 原材料小口合計
		 ON 原材料小口合計.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
		AND 原材料小口合計.[作成日時] = [WTA_営業日報基本].[作成日時]
		AND 原材料小口合計.[企業CD] = [WTA_営業日報基本].[企業CD]
		AND 原材料小口合計.[店舗CD] = [WTA_営業日報基本].[店舗CD]
		AND 原材料小口合計.[区分] = 1
	LEFT JOIN [WTA_営業日報個別明細] AS 経費小口01 WITH(NOLOCK) ON 経費小口01.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費小口01.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費小口01.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費小口01.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費小口01.[区分] = 2 AND 経費小口01.[RANK] = 1
	LEFT JOIN [WTA_営業日報個別明細] AS 経費小口02 WITH(NOLOCK) ON 経費小口02.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費小口02.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費小口02.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費小口02.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費小口02.[区分] = 2 AND 経費小口02.[RANK] = 2
	LEFT JOIN [WTA_営業日報個別明細] AS 経費小口03 WITH(NOLOCK) ON 経費小口03.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費小口03.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費小口03.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費小口03.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費小口03.[区分] = 2 AND 経費小口03.[RANK] = 3
	LEFT JOIN [WTA_営業日報個別明細] AS 経費小口04 WITH(NOLOCK) ON 経費小口04.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費小口04.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費小口04.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費小口04.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費小口04.[区分] = 2 AND 経費小口04.[RANK] = 4
	LEFT JOIN [WTA_営業日報個別明細] AS 経費小口05 WITH(NOLOCK) ON 経費小口05.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費小口05.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費小口05.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費小口05.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費小口05.[区分] = 2 AND 経費小口05.[RANK] = 5
	LEFT JOIN [WTA_営業日報個別明細] AS 経費小口06 WITH(NOLOCK) ON 経費小口06.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費小口06.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費小口06.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費小口06.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費小口06.[区分] = 2 AND 経費小口06.[RANK] = 6
	LEFT JOIN [WTA_営業日報個別明細] AS 経費小口07 WITH(NOLOCK) ON 経費小口07.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費小口07.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費小口07.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費小口07.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費小口07.[区分] = 2 AND 経費小口07.[RANK] = 7
	LEFT JOIN [WTA_営業日報個別明細] AS 経費小口08 WITH(NOLOCK) ON 経費小口08.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費小口08.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費小口08.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費小口08.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費小口08.[区分] = 2 AND 経費小口08.[RANK] = 8
	LEFT JOIN [WTA_営業日報個別明細] AS 経費小口09 WITH(NOLOCK) ON 経費小口09.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費小口09.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費小口09.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費小口09.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費小口09.[区分] = 2 AND 経費小口09.[RANK] = 9
	LEFT JOIN [WTA_営業日報個別明細] AS 経費小口10 WITH(NOLOCK) ON 経費小口10.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費小口10.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費小口10.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費小口10.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費小口10.[区分] = 2 AND 経費小口10.[RANK] = 10
	LEFT JOIN [WTA_営業日報個別明細] AS 経費小口11 WITH(NOLOCK) ON 経費小口11.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費小口11.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費小口11.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費小口11.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費小口11.[区分] = 2 AND 経費小口11.[RANK] = 11
	LEFT JOIN [WTA_営業日報個別明細] AS 経費小口12 WITH(NOLOCK) ON 経費小口12.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費小口12.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費小口12.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費小口12.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費小口12.[区分] = 2 AND 経費小口12.[RANK] = 12
	LEFT JOIN [WTA_営業日報個別明細] AS 経費小口13 WITH(NOLOCK) ON 経費小口13.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費小口13.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費小口13.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費小口13.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費小口13.[区分] = 2 AND 経費小口13.[RANK] = 13
	LEFT JOIN [WTA_営業日報個別明細] AS 経費小口14 WITH(NOLOCK) ON 経費小口14.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費小口14.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費小口14.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費小口14.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費小口14.[区分] = 2 AND 経費小口14.[RANK] = 14
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],[区分],COUNT([キーCD]) AS 件数,SUM([金額]) AS 金額 FROM [WTA_営業日報個別明細] WITH(NOLOCK) GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD],[区分]
		) AS 経費小口合計
		 ON 経費小口合計.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
		AND 経費小口合計.[作成日時] = [WTA_営業日報基本].[作成日時]
		AND 経費小口合計.[企業CD] = [WTA_営業日報基本].[企業CD]
		AND 経費小口合計.[店舗CD] = [WTA_営業日報基本].[店舗CD]
		AND 経費小口合計.[区分] = 2
	LEFT JOIN [WTA_営業日報個別明細] AS 仕入明細01 WITH(NOLOCK) ON 仕入明細01.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 仕入明細01.[作成日時] = [WTA_営業日報基本].[作成日時] AND 仕入明細01.[企業CD] = [WTA_営業日報基本].[企業CD] AND 仕入明細01.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 仕入明細01.[区分] = 3 AND 仕入明細01.[RANK] = 1
	LEFT JOIN [WTA_営業日報個別明細] AS 仕入明細02 WITH(NOLOCK) ON 仕入明細02.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 仕入明細02.[作成日時] = [WTA_営業日報基本].[作成日時] AND 仕入明細02.[企業CD] = [WTA_営業日報基本].[企業CD] AND 仕入明細02.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 仕入明細02.[区分] = 3 AND 仕入明細02.[RANK] = 2
	LEFT JOIN [WTA_営業日報個別明細] AS 仕入明細03 WITH(NOLOCK) ON 仕入明細03.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 仕入明細03.[作成日時] = [WTA_営業日報基本].[作成日時] AND 仕入明細03.[企業CD] = [WTA_営業日報基本].[企業CD] AND 仕入明細03.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 仕入明細03.[区分] = 3 AND 仕入明細03.[RANK] = 3
	LEFT JOIN [WTA_営業日報個別明細] AS 仕入明細04 WITH(NOLOCK) ON 仕入明細04.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 仕入明細04.[作成日時] = [WTA_営業日報基本].[作成日時] AND 仕入明細04.[企業CD] = [WTA_営業日報基本].[企業CD] AND 仕入明細04.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 仕入明細04.[区分] = 3 AND 仕入明細04.[RANK] = 4
	LEFT JOIN [WTA_営業日報個別明細] AS 仕入明細05 WITH(NOLOCK) ON 仕入明細05.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 仕入明細05.[作成日時] = [WTA_営業日報基本].[作成日時] AND 仕入明細05.[企業CD] = [WTA_営業日報基本].[企業CD] AND 仕入明細05.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 仕入明細05.[区分] = 3 AND 仕入明細05.[RANK] = 5
	LEFT JOIN [WTA_営業日報個別明細] AS 仕入明細06 WITH(NOLOCK) ON 仕入明細06.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 仕入明細06.[作成日時] = [WTA_営業日報基本].[作成日時] AND 仕入明細06.[企業CD] = [WTA_営業日報基本].[企業CD] AND 仕入明細06.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 仕入明細06.[区分] = 3 AND 仕入明細06.[RANK] = 6
	LEFT JOIN [WTA_営業日報個別明細] AS 仕入明細07 WITH(NOLOCK) ON 仕入明細07.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 仕入明細07.[作成日時] = [WTA_営業日報基本].[作成日時] AND 仕入明細07.[企業CD] = [WTA_営業日報基本].[企業CD] AND 仕入明細07.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 仕入明細07.[区分] = 3 AND 仕入明細07.[RANK] = 7
	LEFT JOIN [WTA_営業日報個別明細] AS 仕入明細08 WITH(NOLOCK) ON 仕入明細08.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 仕入明細08.[作成日時] = [WTA_営業日報基本].[作成日時] AND 仕入明細08.[企業CD] = [WTA_営業日報基本].[企業CD] AND 仕入明細08.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 仕入明細08.[区分] = 3 AND 仕入明細08.[RANK] = 8
	LEFT JOIN [WTA_営業日報個別明細] AS 仕入明細09 WITH(NOLOCK) ON 仕入明細09.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 仕入明細09.[作成日時] = [WTA_営業日報基本].[作成日時] AND 仕入明細09.[企業CD] = [WTA_営業日報基本].[企業CD] AND 仕入明細09.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 仕入明細09.[区分] = 3 AND 仕入明細09.[RANK] = 9
	LEFT JOIN [WTA_営業日報個別明細] AS 仕入明細10 WITH(NOLOCK) ON 仕入明細10.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 仕入明細10.[作成日時] = [WTA_営業日報基本].[作成日時] AND 仕入明細10.[企業CD] = [WTA_営業日報基本].[企業CD] AND 仕入明細10.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 仕入明細10.[区分] = 3 AND 仕入明細10.[RANK] = 10
	LEFT JOIN [WTA_営業日報個別明細] AS 仕入明細11 WITH(NOLOCK) ON 仕入明細11.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 仕入明細11.[作成日時] = [WTA_営業日報基本].[作成日時] AND 仕入明細11.[企業CD] = [WTA_営業日報基本].[企業CD] AND 仕入明細11.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 仕入明細11.[区分] = 3 AND 仕入明細11.[RANK] = 11
	LEFT JOIN [WTA_営業日報個別明細] AS 仕入明細12 WITH(NOLOCK) ON 仕入明細12.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 仕入明細12.[作成日時] = [WTA_営業日報基本].[作成日時] AND 仕入明細12.[企業CD] = [WTA_営業日報基本].[企業CD] AND 仕入明細12.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 仕入明細12.[区分] = 3 AND 仕入明細12.[RANK] = 12
	LEFT JOIN [WTA_営業日報個別明細] AS 仕入明細13 WITH(NOLOCK) ON 仕入明細13.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 仕入明細13.[作成日時] = [WTA_営業日報基本].[作成日時] AND 仕入明細13.[企業CD] = [WTA_営業日報基本].[企業CD] AND 仕入明細13.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 仕入明細13.[区分] = 3 AND 仕入明細13.[RANK] = 13
	LEFT JOIN [WTA_営業日報個別明細] AS 仕入明細14 WITH(NOLOCK) ON 仕入明細14.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 仕入明細14.[作成日時] = [WTA_営業日報基本].[作成日時] AND 仕入明細14.[企業CD] = [WTA_営業日報基本].[企業CD] AND 仕入明細14.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 仕入明細14.[区分] = 3 AND 仕入明細14.[RANK] = 14
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],[区分],COUNT([キーCD]) AS 件数,SUM([金額]) AS 金額,SUM([累計]) AS 累計 FROM [WTA_営業日報個別明細] WITH(NOLOCK) GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD],[区分]
		) AS 仕入明細合計
		 ON 仕入明細合計.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
		AND 仕入明細合計.[作成日時] = [WTA_営業日報基本].[作成日時]
		AND 仕入明細合計.[企業CD] = [WTA_営業日報基本].[企業CD]
		AND 仕入明細合計.[店舗CD] = [WTA_営業日報基本].[店舗CD]
		AND 仕入明細合計.[区分] = 3
	LEFT JOIN [WTA_営業日報個別明細] AS 経費明細01 WITH(NOLOCK) ON 経費明細01.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費明細01.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費明細01.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費明細01.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費明細01.[区分] = 4 AND 経費明細01.[RANK] = 1
	LEFT JOIN [WTA_営業日報個別明細] AS 経費明細02 WITH(NOLOCK) ON 経費明細02.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費明細02.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費明細02.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費明細02.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費明細02.[区分] = 4 AND 経費明細02.[RANK] = 2
	LEFT JOIN [WTA_営業日報個別明細] AS 経費明細03 WITH(NOLOCK) ON 経費明細03.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費明細03.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費明細03.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費明細03.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費明細03.[区分] = 4 AND 経費明細03.[RANK] = 3
	LEFT JOIN [WTA_営業日報個別明細] AS 経費明細04 WITH(NOLOCK) ON 経費明細04.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費明細04.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費明細04.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費明細04.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費明細04.[区分] = 4 AND 経費明細04.[RANK] = 4
	LEFT JOIN [WTA_営業日報個別明細] AS 経費明細05 WITH(NOLOCK) ON 経費明細05.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費明細05.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費明細05.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費明細05.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費明細05.[区分] = 4 AND 経費明細05.[RANK] = 5
	LEFT JOIN [WTA_営業日報個別明細] AS 経費明細06 WITH(NOLOCK) ON 経費明細06.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費明細06.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費明細06.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費明細06.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費明細06.[区分] = 4 AND 経費明細06.[RANK] = 6
	LEFT JOIN [WTA_営業日報個別明細] AS 経費明細07 WITH(NOLOCK) ON 経費明細07.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費明細07.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費明細07.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費明細07.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費明細07.[区分] = 4 AND 経費明細07.[RANK] = 7
	LEFT JOIN [WTA_営業日報個別明細] AS 経費明細08 WITH(NOLOCK) ON 経費明細08.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費明細08.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費明細08.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費明細08.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費明細08.[区分] = 4 AND 経費明細08.[RANK] = 8
	LEFT JOIN [WTA_営業日報個別明細] AS 経費明細09 WITH(NOLOCK) ON 経費明細09.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費明細09.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費明細09.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費明細09.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費明細09.[区分] = 4 AND 経費明細09.[RANK] = 9
	LEFT JOIN [WTA_営業日報個別明細] AS 経費明細10 WITH(NOLOCK) ON 経費明細10.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費明細10.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費明細10.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費明細10.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費明細10.[区分] = 4 AND 経費明細10.[RANK] = 10
	LEFT JOIN [WTA_営業日報個別明細] AS 経費明細11 WITH(NOLOCK) ON 経費明細11.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費明細11.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費明細11.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費明細11.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費明細11.[区分] = 4 AND 経費明細11.[RANK] = 11
	LEFT JOIN [WTA_営業日報個別明細] AS 経費明細12 WITH(NOLOCK) ON 経費明細12.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費明細12.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費明細12.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費明細12.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費明細12.[区分] = 4 AND 経費明細12.[RANK] = 12
	LEFT JOIN [WTA_営業日報個別明細] AS 経費明細13 WITH(NOLOCK) ON 経費明細13.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費明細13.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費明細13.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費明細13.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費明細13.[区分] = 4 AND 経費明細13.[RANK] = 13
	LEFT JOIN [WTA_営業日報個別明細] AS 経費明細14 WITH(NOLOCK) ON 経費明細14.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 経費明細14.[作成日時] = [WTA_営業日報基本].[作成日時] AND 経費明細14.[企業CD] = [WTA_営業日報基本].[企業CD] AND 経費明細14.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 経費明細14.[区分] = 4 AND 経費明細14.[RANK] = 14
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],[区分],COUNT([キーCD]) AS 件数,SUM([金額]) AS 金額,SUM([累計]) AS 累計 FROM [WTA_営業日報個別明細] WITH(NOLOCK) GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD],[区分]
		) AS 経費明細合計
		 ON 経費明細合計.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
		AND 経費明細合計.[作成日時] = [WTA_営業日報基本].[作成日時]
		AND 経費明細合計.[企業CD] = [WTA_営業日報基本].[企業CD]
		AND 経費明細合計.[店舗CD] = [WTA_営業日報基本].[店舗CD]
		AND 経費明細合計.[区分] = 4
	LEFT JOIN [WTA_営業日報個別明細] AS 販促明細01 WITH(NOLOCK) ON 販促明細01.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 販促明細01.[作成日時] = [WTA_営業日報基本].[作成日時] AND 販促明細01.[企業CD] = [WTA_営業日報基本].[企業CD] AND 販促明細01.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 販促明細01.[区分] = 5 AND 販促明細01.[RANK] = 1
	LEFT JOIN [WTA_営業日報個別明細] AS 販促明細02 WITH(NOLOCK) ON 販促明細02.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 販促明細02.[作成日時] = [WTA_営業日報基本].[作成日時] AND 販促明細02.[企業CD] = [WTA_営業日報基本].[企業CD] AND 販促明細02.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 販促明細02.[区分] = 5 AND 販促明細02.[RANK] = 2
	LEFT JOIN [WTA_営業日報個別明細] AS 販促明細03 WITH(NOLOCK) ON 販促明細03.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 販促明細03.[作成日時] = [WTA_営業日報基本].[作成日時] AND 販促明細03.[企業CD] = [WTA_営業日報基本].[企業CD] AND 販促明細03.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 販促明細03.[区分] = 5 AND 販促明細03.[RANK] = 3
	LEFT JOIN [WTA_営業日報個別明細] AS 販促明細04 WITH(NOLOCK) ON 販促明細04.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 販促明細04.[作成日時] = [WTA_営業日報基本].[作成日時] AND 販促明細04.[企業CD] = [WTA_営業日報基本].[企業CD] AND 販促明細04.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 販促明細04.[区分] = 5 AND 販促明細04.[RANK] = 4
	LEFT JOIN [WTA_営業日報個別明細] AS 販促明細05 WITH(NOLOCK) ON 販促明細05.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 販促明細05.[作成日時] = [WTA_営業日報基本].[作成日時] AND 販促明細05.[企業CD] = [WTA_営業日報基本].[企業CD] AND 販促明細05.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 販促明細05.[区分] = 5 AND 販促明細05.[RANK] = 5
	LEFT JOIN [WTA_営業日報個別明細] AS 販促明細06 WITH(NOLOCK) ON 販促明細06.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 販促明細06.[作成日時] = [WTA_営業日報基本].[作成日時] AND 販促明細06.[企業CD] = [WTA_営業日報基本].[企業CD] AND 販促明細06.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 販促明細06.[区分] = 5 AND 販促明細06.[RANK] = 6
	LEFT JOIN [WTA_営業日報個別明細] AS 販促明細07 WITH(NOLOCK) ON 販促明細07.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 販促明細07.[作成日時] = [WTA_営業日報基本].[作成日時] AND 販促明細07.[企業CD] = [WTA_営業日報基本].[企業CD] AND 販促明細07.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 販促明細07.[区分] = 5 AND 販促明細07.[RANK] = 7
	LEFT JOIN [WTA_営業日報個別明細] AS 販促明細08 WITH(NOLOCK) ON 販促明細08.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 販促明細08.[作成日時] = [WTA_営業日報基本].[作成日時] AND 販促明細08.[企業CD] = [WTA_営業日報基本].[企業CD] AND 販促明細08.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 販促明細08.[区分] = 5 AND 販促明細08.[RANK] = 8
	LEFT JOIN [WTA_営業日報個別明細] AS 販促明細09 WITH(NOLOCK) ON 販促明細09.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 販促明細09.[作成日時] = [WTA_営業日報基本].[作成日時] AND 販促明細09.[企業CD] = [WTA_営業日報基本].[企業CD] AND 販促明細09.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 販促明細09.[区分] = 5 AND 販促明細09.[RANK] = 9
	LEFT JOIN [WTA_営業日報個別明細] AS 販促明細10 WITH(NOLOCK) ON 販促明細10.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 販促明細10.[作成日時] = [WTA_営業日報基本].[作成日時] AND 販促明細10.[企業CD] = [WTA_営業日報基本].[企業CD] AND 販促明細10.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 販促明細10.[区分] = 5 AND 販促明細10.[RANK] = 10
	LEFT JOIN [WTA_営業日報個別明細] AS 販促明細11 WITH(NOLOCK) ON 販促明細11.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 販促明細11.[作成日時] = [WTA_営業日報基本].[作成日時] AND 販促明細11.[企業CD] = [WTA_営業日報基本].[企業CD] AND 販促明細11.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 販促明細11.[区分] = 5 AND 販促明細11.[RANK] = 11
	LEFT JOIN [WTA_営業日報個別明細] AS 販促明細12 WITH(NOLOCK) ON 販促明細12.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 販促明細12.[作成日時] = [WTA_営業日報基本].[作成日時] AND 販促明細12.[企業CD] = [WTA_営業日報基本].[企業CD] AND 販促明細12.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 販促明細12.[区分] = 5 AND 販促明細12.[RANK] = 12
	LEFT JOIN [WTA_営業日報個別明細] AS 販促明細13 WITH(NOLOCK) ON 販促明細13.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 販促明細13.[作成日時] = [WTA_営業日報基本].[作成日時] AND 販促明細13.[企業CD] = [WTA_営業日報基本].[企業CD] AND 販促明細13.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 販促明細13.[区分] = 5 AND 販促明細13.[RANK] = 13
	LEFT JOIN [WTA_営業日報個別明細] AS 販促明細14 WITH(NOLOCK) ON 販促明細14.[SESSIONID] = [WTA_営業日報基本].[SESSIONID] AND 販促明細14.[作成日時] = [WTA_営業日報基本].[作成日時] AND 販促明細14.[企業CD] = [WTA_営業日報基本].[企業CD] AND 販促明細14.[店舗CD] = [WTA_営業日報基本].[店舗CD] AND 販促明細14.[区分] = 5 AND 販促明細14.[RANK] = 14
	LEFT JOIN (SELECT [SESSIONID],[作成日時],[企業CD],[店舗CD],[区分],COUNT([キーCD]) AS 件数,SUM([数量]) AS 数量,SUM([金額]) AS 金額,SUM([累計]) AS 累計 FROM [WTA_営業日報個別明細] WITH(NOLOCK) GROUP BY [SESSIONID],[作成日時],[企業CD],[店舗CD],[区分]
		) AS 販促明細合計
		 ON 販促明細合計.[SESSIONID] = [WTA_営業日報基本].[SESSIONID]
		AND 販促明細合計.[作成日時] = [WTA_営業日報基本].[作成日時]
		AND 販促明細合計.[企業CD] = [WTA_営業日報基本].[企業CD]
		AND 販促明細合計.[店舗CD] = [WTA_営業日報基本].[店舗CD]
		AND 販促明細合計.[区分] = 5
	WHERE [WTA_営業日報基本].[SESSIONID] = @varSessionID
	  AND [WTA_営業日報基本].[作成日時] = @varCreateDate
	ORDER BY SHEET_KEY

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
