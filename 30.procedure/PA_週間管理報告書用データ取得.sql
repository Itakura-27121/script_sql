if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PA_週間管理報告書用データ取得]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PA_週間管理報告書用データ取得]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE PA_週間管理報告書用データ取得
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PA_週間管理報告書用データ取得
 *	機能概要	: 週間管理報告書用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *	備考		: 
 *	更新履歴	: Rev 13.3.6   No.12_043 虎コーポレーション 新規作成 by 吉村
 ************************************************************************/

	-- 週間管理報告書用データ取得
	SELECT
		 RIGHT('0000000000000' + CAST([WTA_週間管理報告書HF].[企業CD] * 100000 + [WTA_週間管理報告書HF].[店舗CD] AS VARCHAR), 13) AS SHEET_KEY
		,CASE WHEN [WTA_週間管理報告書HF].[店舗CD] > 9999
		 THEN [WTA_週間管理報告書HF].[店舗名称]
		 ELSE CAST([WTA_週間管理報告書HF].[店舗CD] AS VARCHAR) + '_' + [WTA_週間管理報告書HF].[店舗名称]
		 END AS SHEET_NAME
		,LEFT([WTA_週間管理報告書HF].[作成日時], 16) AS 出力日付
		,[WTA_週間管理報告書HF].[対象日FROM] + '～' + [WTA_週間管理報告書HF].[対象日TO] AS 対象期間
		,CASE WHEN [WTA_週間管理報告書HF].[企業Lコード] IS NULL THEN '' ELSE '企業名' END AS 企業Lラベル
		,CASE WHEN [WTA_週間管理報告書HF].[企業Lコード] IS NULL THEN '' ELSE '：' END AS 企業Lコロン
		,[WTA_週間管理報告書HF].[企業Lコード]
		,[WTA_週間管理報告書HF].[企業L名称]
		,CASE WHEN [WTA_週間管理報告書HF].[企業Rコード] IS NULL THEN '' ELSE [WTA_週間管理報告書HF].[企業Rラベル] END AS 企業Rラベル
		,CASE WHEN [WTA_週間管理報告書HF].[企業Rコード] IS NULL THEN '' ELSE '：' END AS 企業Rコロン
		,[WTA_週間管理報告書HF].[企業Rコード]
		,[WTA_週間管理報告書HF].[企業R名称]
		,CASE WHEN [WTA_週間管理報告書HF].[店舗CD] > 9999 THEN '総合計' ELSE '店舗名' END AS 店舗ラベル
		,CASE WHEN [WTA_週間管理報告書HF].[店舗CD] > 9999 THEN NULL ELSE '：' END AS 店舗コロン
		,CASE WHEN [WTA_週間管理報告書HF].[店舗CD] > 9999 THEN NULL ELSE [WTA_週間管理報告書HF].[店舗CD] END AS 店舗コード
		,CASE WHEN [WTA_週間管理報告書HF].[店舗CD] > 9999 THEN NULL ELSE [WTA_週間管理報告書HF].[店舗名称] END AS 店舗名称
		,CASE [WTA_週間管理報告書HF].[分析金額]
		 WHEN 0 THEN '売上高は総売上(税込)で算出されています'
		 WHEN 1 THEN '売上高は総売上(税抜)で算出されています'
		 WHEN 2 THEN '売上高は純売上(税込)で算出されています'
		 WHEN 3 THEN '売上高は純売上(税抜)で算出されています'
		 END AS 分析金額メッセージ
		,CASE [WTA_週間管理報告書HF].[人件費表示区分]
		 WHEN 0 THEN ''
		 WHEN 1 THEN '人件費には交通費が含まれています'
		 WHEN 2 THEN '人件費にはカウント金額が含まれています'
		 WHEN 3 THEN '人件費には交通費とカウント金額が含まれています'
		 END AS 人件費メッセージ
		,CASE [WTA_週間管理報告書HF].[前年日区分]
		 WHEN 0 THEN '前年実績は前年同日で算出されています'
		 WHEN 1 THEN '前年実績は前年同曜日で算出されています'
		 END AS 前年比メッセージ
		,CAST(MONTH(週間管理報告書MF1.[年月日]) AS VARCHAR) + '月' + CAST(DAY(週間管理報告書MF1.[年月日]) AS VARCHAR) + '日' AS 売上高01_月日
		,CASE 週間管理報告書MF1.[曜日区分_当年]
		 WHEN 1 THEN '日'
		 WHEN 2 THEN '月'
		 WHEN 3 THEN '火'
		 WHEN 4 THEN '水'
		 WHEN 5 THEN '木'
		 WHEN 6 THEN '金'
		 WHEN 7 THEN '土'
		 END AS 売上高01_曜日
		,CASE 週間管理報告書MF1.[天候]
		 WHEN 0 THEN '未入力'
		 WHEN 1 THEN '晴'
		 WHEN 2 THEN '曇'
		 WHEN 3 THEN '雨'
		 WHEN 4 THEN '雪'
		 WHEN 5 THEN 'その他'
		 END AS 売上高01_天気
		,CAST(週間管理報告書MF1.[売上高_予算] AS NUMERIC(13,4)) / 1000 AS 売上高01_予算
		,CAST(週間管理報告書MF1.[売上高_前年] AS NUMERIC(13,4)) / 1000 AS 売上高01_前年
		,CAST(週間管理報告書MF1.[売上高_当年] AS NUMERIC(13,4)) / 1000 AS 売上高01_当年
		,CAST(MONTH(週間管理報告書MF2.[年月日]) AS VARCHAR) + '月' + CAST(DAY(週間管理報告書MF2.[年月日]) AS VARCHAR) + '日' AS 売上高02_月日
		,CASE 週間管理報告書MF2.[曜日区分_当年]
		 WHEN 1 THEN '日'
		 WHEN 2 THEN '月'
		 WHEN 3 THEN '火'
		 WHEN 4 THEN '水'
		 WHEN 5 THEN '木'
		 WHEN 6 THEN '金'
		 WHEN 7 THEN '土'
		 END AS 売上高02_曜日
		,CASE 週間管理報告書MF2.[天候]
		 WHEN 0 THEN '未入力'
		 WHEN 1 THEN '晴'
		 WHEN 2 THEN '曇'
		 WHEN 3 THEN '雨'
		 WHEN 4 THEN '雪'
		 WHEN 5 THEN 'その他'
		 END AS 売上高02_天気
		,CAST(週間管理報告書MF2.[売上高_予算] AS NUMERIC(13,4)) / 1000 AS 売上高02_予算
		,CAST(週間管理報告書MF2.[売上高_前年] AS NUMERIC(13,4)) / 1000 AS 売上高02_前年
		,CAST(週間管理報告書MF2.[売上高_当年] AS NUMERIC(13,4)) / 1000 AS 売上高02_当年
		,CAST(MONTH(週間管理報告書MF3.[年月日]) AS VARCHAR) + '月' + CAST(DAY(週間管理報告書MF3.[年月日]) AS VARCHAR) + '日' AS 売上高03_月日
		,CASE 週間管理報告書MF3.[曜日区分_当年]
		 WHEN 1 THEN '日'
		 WHEN 2 THEN '月'
		 WHEN 3 THEN '火'
		 WHEN 4 THEN '水'
		 WHEN 5 THEN '木'
		 WHEN 6 THEN '金'
		 WHEN 7 THEN '土'
		 END AS 売上高03_曜日
		,CASE 週間管理報告書MF3.[天候]
		 WHEN 0 THEN '未入力'
		 WHEN 1 THEN '晴'
		 WHEN 2 THEN '曇'
		 WHEN 3 THEN '雨'
		 WHEN 4 THEN '雪'
		 WHEN 5 THEN 'その他'
		 END AS 売上高03_天気
		,CAST(週間管理報告書MF3.[売上高_予算] AS NUMERIC(13,4)) / 1000 AS 売上高03_予算
		,CAST(週間管理報告書MF3.[売上高_前年] AS NUMERIC(13,4)) / 1000 AS 売上高03_前年
		,CAST(週間管理報告書MF3.[売上高_当年] AS NUMERIC(13,4)) / 1000 AS 売上高03_当年
		,CAST(MONTH(週間管理報告書MF4.[年月日]) AS VARCHAR) + '月' + CAST(DAY(週間管理報告書MF4.[年月日]) AS VARCHAR) + '日' AS 売上高04_月日
		,CASE 週間管理報告書MF4.[曜日区分_当年]
		 WHEN 1 THEN '日'
		 WHEN 2 THEN '月'
		 WHEN 3 THEN '火'
		 WHEN 4 THEN '水'
		 WHEN 5 THEN '木'
		 WHEN 6 THEN '金'
		 WHEN 7 THEN '土'
		 END AS 売上高04_曜日
		,CASE 週間管理報告書MF4.[天候]
		 WHEN 0 THEN '未入力'
		 WHEN 1 THEN '晴'
		 WHEN 2 THEN '曇'
		 WHEN 3 THEN '雨'
		 WHEN 4 THEN '雪'
		 WHEN 5 THEN 'その他'
		 END AS 売上高04_天気
		,CAST(週間管理報告書MF4.[売上高_予算] AS NUMERIC(13,4)) / 1000 AS 売上高04_予算
		,CAST(週間管理報告書MF4.[売上高_前年] AS NUMERIC(13,4)) / 1000 AS 売上高04_前年
		,CAST(週間管理報告書MF4.[売上高_当年] AS NUMERIC(13,4)) / 1000 AS 売上高04_当年
		,CAST(MONTH(週間管理報告書MF5.[年月日]) AS VARCHAR) + '月' + CAST(DAY(週間管理報告書MF5.[年月日]) AS VARCHAR) + '日' AS 売上高05_月日
		,CASE 週間管理報告書MF5.[曜日区分_当年]
		 WHEN 1 THEN '日'
		 WHEN 2 THEN '月'
		 WHEN 3 THEN '火'
		 WHEN 4 THEN '水'
		 WHEN 5 THEN '木'
		 WHEN 6 THEN '金'
		 WHEN 7 THEN '土'
		 END AS 売上高05_曜日
		,CASE 週間管理報告書MF5.[天候]
		 WHEN 0 THEN '未入力'
		 WHEN 1 THEN '晴'
		 WHEN 2 THEN '曇'
		 WHEN 3 THEN '雨'
		 WHEN 4 THEN '雪'
		 WHEN 5 THEN 'その他'
		 END AS 売上高05_天気
		,CAST(週間管理報告書MF5.[売上高_予算] AS NUMERIC(13,4)) / 1000 AS 売上高05_予算
		,CAST(週間管理報告書MF5.[売上高_前年] AS NUMERIC(13,4)) / 1000 AS 売上高05_前年
		,CAST(週間管理報告書MF5.[売上高_当年] AS NUMERIC(13,4)) / 1000 AS 売上高05_当年
		,CAST(MONTH(週間管理報告書MF6.[年月日]) AS VARCHAR) + '月' + CAST(DAY(週間管理報告書MF6.[年月日]) AS VARCHAR) + '日' AS 売上高06_月日
		,CASE 週間管理報告書MF6.[曜日区分_当年]
		 WHEN 1 THEN '日'
		 WHEN 2 THEN '月'
		 WHEN 3 THEN '火'
		 WHEN 4 THEN '水'
		 WHEN 5 THEN '木'
		 WHEN 6 THEN '金'
		 WHEN 7 THEN '土'
		 END AS 売上高06_曜日
		,CASE 週間管理報告書MF6.[天候]
		 WHEN 0 THEN '未入力'
		 WHEN 1 THEN '晴'
		 WHEN 2 THEN '曇'
		 WHEN 3 THEN '雨'
		 WHEN 4 THEN '雪'
		 WHEN 5 THEN 'その他'
		 END AS 売上高06_天気
		,CAST(週間管理報告書MF6.[売上高_予算] AS NUMERIC(13,4)) / 1000 AS 売上高06_予算
		,CAST(週間管理報告書MF6.[売上高_前年] AS NUMERIC(13,4)) / 1000 AS 売上高06_前年
		,CAST(週間管理報告書MF6.[売上高_当年] AS NUMERIC(13,4)) / 1000 AS 売上高06_当年
		,CAST(MONTH(週間管理報告書MF7.[年月日]) AS VARCHAR) + '月' + CAST(DAY(週間管理報告書MF7.[年月日]) AS VARCHAR) + '日' AS 売上高07_月日
		,CASE 週間管理報告書MF7.[曜日区分_当年]
		 WHEN 1 THEN '日'
		 WHEN 2 THEN '月'
		 WHEN 3 THEN '火'
		 WHEN 4 THEN '水'
		 WHEN 5 THEN '木'
		 WHEN 6 THEN '金'
		 WHEN 7 THEN '土'
		 END AS 売上高07_曜日
		,CASE 週間管理報告書MF7.[天候]
		 WHEN 0 THEN '未入力'
		 WHEN 1 THEN '晴'
		 WHEN 2 THEN '曇'
		 WHEN 3 THEN '雨'
		 WHEN 4 THEN '雪'
		 WHEN 5 THEN 'その他'
		 END AS 売上高07_天気
		,CAST(週間管理報告書MF7.[売上高_予算] AS NUMERIC(13,4)) / 1000 AS 売上高07_予算
		,CAST(週間管理報告書MF7.[売上高_前年] AS NUMERIC(13,4)) / 1000 AS 売上高07_前年
		,CAST(週間管理報告書MF7.[売上高_当年] AS NUMERIC(13,4)) / 1000 AS 売上高07_当年
		,[WTA_週間管理報告書HF].[時間帯別売上_名称1] AS 時間帯別売上_名称1
		,[WTA_週間管理報告書HF].[時間帯別売上_名称2] AS 時間帯別売上_名称2
		,[WTA_週間管理報告書HF].[時間帯別売上_名称3] AS 時間帯別売上_名称3
		,CAST(週間管理報告書MF1.[時間帯別売上金額_前年1] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上01_前年1
		,CAST(週間管理報告書MF1.[時間帯別売上金額_当年1] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上01_当年1
		,CAST(週間管理報告書MF1.[時間帯別売上金額_前年2] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上01_前年2
		,CAST(週間管理報告書MF1.[時間帯別売上金額_当年2] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上01_当年2
		,CAST(週間管理報告書MF1.[時間帯別売上金額_前年3] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上01_前年3
		,CAST(週間管理報告書MF1.[時間帯別売上金額_当年3] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上01_当年3
		,CAST(週間管理報告書MF1.[時間帯別売上金額_前年計] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上01_前年計
		,CAST(週間管理報告書MF1.[時間帯別売上金額_当年計] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上01_当年計
		,CAST(週間管理報告書MF2.[時間帯別売上金額_前年1] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上02_前年1
		,CAST(週間管理報告書MF2.[時間帯別売上金額_当年1] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上02_当年1
		,CAST(週間管理報告書MF2.[時間帯別売上金額_前年2] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上02_前年2
		,CAST(週間管理報告書MF2.[時間帯別売上金額_当年2] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上02_当年2
		,CAST(週間管理報告書MF2.[時間帯別売上金額_前年3] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上02_前年3
		,CAST(週間管理報告書MF2.[時間帯別売上金額_当年3] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上02_当年3
		,CAST(週間管理報告書MF2.[時間帯別売上金額_前年計] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上02_前年計
		,CAST(週間管理報告書MF2.[時間帯別売上金額_当年計] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上02_当年計
		,CAST(週間管理報告書MF3.[時間帯別売上金額_前年1] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上03_前年1
		,CAST(週間管理報告書MF3.[時間帯別売上金額_当年1] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上03_当年1
		,CAST(週間管理報告書MF3.[時間帯別売上金額_前年2] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上03_前年2
		,CAST(週間管理報告書MF3.[時間帯別売上金額_当年2] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上03_当年2
		,CAST(週間管理報告書MF3.[時間帯別売上金額_前年3] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上03_前年3
		,CAST(週間管理報告書MF3.[時間帯別売上金額_当年3] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上03_当年3
		,CAST(週間管理報告書MF3.[時間帯別売上金額_前年計] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上03_前年計
		,CAST(週間管理報告書MF3.[時間帯別売上金額_当年計] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上03_当年計
		,CAST(週間管理報告書MF4.[時間帯別売上金額_前年1] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上04_前年1
		,CAST(週間管理報告書MF4.[時間帯別売上金額_当年1] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上04_当年1
		,CAST(週間管理報告書MF4.[時間帯別売上金額_前年2] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上04_前年2
		,CAST(週間管理報告書MF4.[時間帯別売上金額_当年2] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上04_当年2
		,CAST(週間管理報告書MF4.[時間帯別売上金額_前年3] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上04_前年3
		,CAST(週間管理報告書MF4.[時間帯別売上金額_当年3] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上04_当年3
		,CAST(週間管理報告書MF4.[時間帯別売上金額_前年計] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上04_前年計
		,CAST(週間管理報告書MF4.[時間帯別売上金額_当年計] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上04_当年計
		,CAST(週間管理報告書MF5.[時間帯別売上金額_前年1] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上05_前年1
		,CAST(週間管理報告書MF5.[時間帯別売上金額_当年1] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上05_当年1
		,CAST(週間管理報告書MF5.[時間帯別売上金額_前年2] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上05_前年2
		,CAST(週間管理報告書MF5.[時間帯別売上金額_当年2] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上05_当年2
		,CAST(週間管理報告書MF5.[時間帯別売上金額_前年3] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上05_前年3
		,CAST(週間管理報告書MF5.[時間帯別売上金額_当年3] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上05_当年3
		,CAST(週間管理報告書MF5.[時間帯別売上金額_前年計] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上05_前年計
		,CAST(週間管理報告書MF5.[時間帯別売上金額_当年計] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上05_当年計
		,CAST(週間管理報告書MF6.[時間帯別売上金額_前年1] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上06_前年1
		,CAST(週間管理報告書MF6.[時間帯別売上金額_当年1] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上06_当年1
		,CAST(週間管理報告書MF6.[時間帯別売上金額_前年2] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上06_前年2
		,CAST(週間管理報告書MF6.[時間帯別売上金額_当年2] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上06_当年2
		,CAST(週間管理報告書MF6.[時間帯別売上金額_前年3] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上06_前年3
		,CAST(週間管理報告書MF6.[時間帯別売上金額_当年3] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上06_当年3
		,CAST(週間管理報告書MF6.[時間帯別売上金額_前年計] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上06_前年計
		,CAST(週間管理報告書MF6.[時間帯別売上金額_当年計] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上06_当年計
		,CAST(週間管理報告書MF7.[時間帯別売上金額_前年1] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上07_前年1
		,CAST(週間管理報告書MF7.[時間帯別売上金額_当年1] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上07_当年1
		,CAST(週間管理報告書MF7.[時間帯別売上金額_前年2] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上07_前年2
		,CAST(週間管理報告書MF7.[時間帯別売上金額_当年2] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上07_当年2
		,CAST(週間管理報告書MF7.[時間帯別売上金額_前年3] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上07_前年3
		,CAST(週間管理報告書MF7.[時間帯別売上金額_当年3] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上07_当年3
		,CAST(週間管理報告書MF7.[時間帯別売上金額_前年計] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上07_前年計
		,CAST(週間管理報告書MF7.[時間帯別売上金額_当年計] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上07_当年計
		,CAST(週間管理報告書MF8.[時間帯別売上金額_前年1] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上平日平均_前年1
		,CAST(週間管理報告書MF8.[時間帯別売上金額_当年1] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上平日平均_当年1
		,CAST(週間管理報告書MF8.[時間帯別売上金額_前年2] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上平日平均_前年2
		,CAST(週間管理報告書MF8.[時間帯別売上金額_当年2] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上平日平均_当年2
		,CAST(週間管理報告書MF8.[時間帯別売上金額_前年3] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上平日平均_前年3
		,CAST(週間管理報告書MF8.[時間帯別売上金額_当年3] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上平日平均_当年3
		,CAST(週間管理報告書MF8.[時間帯別売上金額_前年計] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上平日平均_前年計
		,CAST(週間管理報告書MF8.[時間帯別売上金額_当年計] AS NUMERIC(13,4)) / 1000 AS 時間帯別売上平日平均_当年計
		,週間管理報告書MF1.[時間帯別売上客数_前年1] AS 時間帯別客数01_前年1
		,週間管理報告書MF1.[時間帯別売上客数_当年1] AS 時間帯別客数01_当年1
		,週間管理報告書MF1.[時間帯別売上客数_前年2] AS 時間帯別客数01_前年2
		,週間管理報告書MF1.[時間帯別売上客数_当年2] AS 時間帯別客数01_当年2
		,週間管理報告書MF1.[時間帯別売上客数_前年3] AS 時間帯別客数01_前年3
		,週間管理報告書MF1.[時間帯別売上客数_当年3] AS 時間帯別客数01_当年3
		,週間管理報告書MF1.[時間帯別売上客数_前年計] AS 時間帯別客数01_前年計
		,週間管理報告書MF1.[時間帯別売上客数_当年計] AS 時間帯別客数01_当年計
		,週間管理報告書MF2.[時間帯別売上客数_前年1] AS 時間帯別客数02_前年1
		,週間管理報告書MF2.[時間帯別売上客数_当年1] AS 時間帯別客数02_当年1
		,週間管理報告書MF2.[時間帯別売上客数_前年2] AS 時間帯別客数02_前年2
		,週間管理報告書MF2.[時間帯別売上客数_当年2] AS 時間帯別客数02_当年2
		,週間管理報告書MF2.[時間帯別売上客数_前年3] AS 時間帯別客数02_前年3
		,週間管理報告書MF2.[時間帯別売上客数_当年3] AS 時間帯別客数02_当年3
		,週間管理報告書MF2.[時間帯別売上客数_前年計] AS 時間帯別客数02_前年計
		,週間管理報告書MF2.[時間帯別売上客数_当年計] AS 時間帯別客数02_当年計
		,週間管理報告書MF3.[時間帯別売上客数_前年1] AS 時間帯別客数03_前年1
		,週間管理報告書MF3.[時間帯別売上客数_当年1] AS 時間帯別客数03_当年1
		,週間管理報告書MF3.[時間帯別売上客数_前年2] AS 時間帯別客数03_前年2
		,週間管理報告書MF3.[時間帯別売上客数_当年2] AS 時間帯別客数03_当年2
		,週間管理報告書MF3.[時間帯別売上客数_前年3] AS 時間帯別客数03_前年3
		,週間管理報告書MF3.[時間帯別売上客数_当年3] AS 時間帯別客数03_当年3
		,週間管理報告書MF3.[時間帯別売上客数_前年計] AS 時間帯別客数03_前年計
		,週間管理報告書MF3.[時間帯別売上客数_当年計] AS 時間帯別客数03_当年計
		,週間管理報告書MF4.[時間帯別売上客数_前年1] AS 時間帯別客数04_前年1
		,週間管理報告書MF4.[時間帯別売上客数_当年1] AS 時間帯別客数04_当年1
		,週間管理報告書MF4.[時間帯別売上客数_前年2] AS 時間帯別客数04_前年2
		,週間管理報告書MF4.[時間帯別売上客数_当年2] AS 時間帯別客数04_当年2
		,週間管理報告書MF4.[時間帯別売上客数_前年3] AS 時間帯別客数04_前年3
		,週間管理報告書MF4.[時間帯別売上客数_当年3] AS 時間帯別客数04_当年3
		,週間管理報告書MF4.[時間帯別売上客数_前年計] AS 時間帯別客数04_前年計
		,週間管理報告書MF4.[時間帯別売上客数_当年計] AS 時間帯別客数04_当年計
		,週間管理報告書MF5.[時間帯別売上客数_前年1] AS 時間帯別客数05_前年1
		,週間管理報告書MF5.[時間帯別売上客数_当年1] AS 時間帯別客数05_当年1
		,週間管理報告書MF5.[時間帯別売上客数_前年2] AS 時間帯別客数05_前年2
		,週間管理報告書MF5.[時間帯別売上客数_当年2] AS 時間帯別客数05_当年2
		,週間管理報告書MF5.[時間帯別売上客数_前年3] AS 時間帯別客数05_前年3
		,週間管理報告書MF5.[時間帯別売上客数_当年3] AS 時間帯別客数05_当年3
		,週間管理報告書MF5.[時間帯別売上客数_前年計] AS 時間帯別客数05_前年計
		,週間管理報告書MF5.[時間帯別売上客数_当年計] AS 時間帯別客数05_当年計
		,週間管理報告書MF6.[時間帯別売上客数_前年1] AS 時間帯別客数06_前年1
		,週間管理報告書MF6.[時間帯別売上客数_当年1] AS 時間帯別客数06_当年1
		,週間管理報告書MF6.[時間帯別売上客数_前年2] AS 時間帯別客数06_前年2
		,週間管理報告書MF6.[時間帯別売上客数_当年2] AS 時間帯別客数06_当年2
		,週間管理報告書MF6.[時間帯別売上客数_前年3] AS 時間帯別客数06_前年3
		,週間管理報告書MF6.[時間帯別売上客数_当年3] AS 時間帯別客数06_当年3
		,週間管理報告書MF6.[時間帯別売上客数_前年計] AS 時間帯別客数06_前年計
		,週間管理報告書MF6.[時間帯別売上客数_当年計] AS 時間帯別客数06_当年計
		,週間管理報告書MF7.[時間帯別売上客数_前年1] AS 時間帯別客数07_前年1
		,週間管理報告書MF7.[時間帯別売上客数_当年1] AS 時間帯別客数07_当年1
		,週間管理報告書MF7.[時間帯別売上客数_前年2] AS 時間帯別客数07_前年2
		,週間管理報告書MF7.[時間帯別売上客数_当年2] AS 時間帯別客数07_当年2
		,週間管理報告書MF7.[時間帯別売上客数_前年3] AS 時間帯別客数07_前年3
		,週間管理報告書MF7.[時間帯別売上客数_当年3] AS 時間帯別客数07_当年3
		,週間管理報告書MF7.[時間帯別売上客数_前年計] AS 時間帯別客数07_前年計
		,週間管理報告書MF7.[時間帯別売上客数_当年計] AS 時間帯別客数07_当年計
		,週間管理報告書MF8.[時間帯別売上客数_前年1] AS 時間帯別客数平日平均_前年1
		,週間管理報告書MF8.[時間帯別売上客数_当年1] AS 時間帯別客数平日平均_当年1
		,週間管理報告書MF8.[時間帯別売上客数_前年2] AS 時間帯別客数平日平均_前年2
		,週間管理報告書MF8.[時間帯別売上客数_当年2] AS 時間帯別客数平日平均_当年2
		,週間管理報告書MF8.[時間帯別売上客数_前年3] AS 時間帯別客数平日平均_前年3
		,週間管理報告書MF8.[時間帯別売上客数_当年3] AS 時間帯別客数平日平均_当年3
		,週間管理報告書MF8.[時間帯別売上客数_前年計] AS 時間帯別客数平日平均_前年計
		,週間管理報告書MF8.[時間帯別売上客数_当年計] AS 時間帯別客数平日平均_当年計
		,週間管理報告書MF1.[労働時間_計画_実働] AS 労働時間01_計画_実働
		,週間管理報告書MF1.[労働時間_計画_TR] AS 労働時間01_計画_TR
		,週間管理報告書MF1.[労働時間_実績_実働] AS 労働時間01_実績_実働
		,週間管理報告書MF1.[労働時間_実績_TR] AS 労働時間01_実績_TR
		,週間管理報告書MF2.[労働時間_計画_実働] AS 労働時間02_計画_実働
		,週間管理報告書MF2.[労働時間_計画_TR] AS 労働時間02_計画_TR
		,週間管理報告書MF2.[労働時間_実績_実働] AS 労働時間02_実績_実働
		,週間管理報告書MF2.[労働時間_実績_TR] AS 労働時間02_実績_TR
		,週間管理報告書MF3.[労働時間_計画_実働] AS 労働時間03_計画_実働
		,週間管理報告書MF3.[労働時間_計画_TR] AS 労働時間03_計画_TR
		,週間管理報告書MF3.[労働時間_実績_実働] AS 労働時間03_実績_実働
		,週間管理報告書MF3.[労働時間_実績_TR] AS 労働時間03_実績_TR
		,週間管理報告書MF4.[労働時間_計画_実働] AS 労働時間04_計画_実働
		,週間管理報告書MF4.[労働時間_計画_TR] AS 労働時間04_計画_TR
		,週間管理報告書MF4.[労働時間_実績_実働] AS 労働時間04_実績_実働
		,週間管理報告書MF4.[労働時間_実績_TR] AS 労働時間04_実績_TR
		,週間管理報告書MF5.[労働時間_計画_実働] AS 労働時間05_計画_実働
		,週間管理報告書MF5.[労働時間_計画_TR] AS 労働時間05_計画_TR
		,週間管理報告書MF5.[労働時間_実績_実働] AS 労働時間05_実績_実働
		,週間管理報告書MF5.[労働時間_実績_TR] AS 労働時間05_実績_TR
		,週間管理報告書MF6.[労働時間_計画_実働] AS 労働時間06_計画_実働
		,週間管理報告書MF6.[労働時間_計画_TR] AS 労働時間06_計画_TR
		,週間管理報告書MF6.[労働時間_実績_実働] AS 労働時間06_実績_実働
		,週間管理報告書MF6.[労働時間_実績_TR] AS 労働時間06_実績_TR
		,週間管理報告書MF7.[労働時間_計画_実働] AS 労働時間07_計画_実働
		,週間管理報告書MF7.[労働時間_計画_TR] AS 労働時間07_計画_TR
		,週間管理報告書MF7.[労働時間_実績_実働] AS 労働時間07_実績_実働
		,週間管理報告書MF7.[労働時間_実績_TR] AS 労働時間07_実績_TR
		,[WTA_週間管理報告書HF].[人件費_計画] AS 予測人件費
		,[WTA_週間管理報告書HF].[人件費_実績] AS 実人件費
		,CASE WHEN [WTA_週間管理報告書HF].[前週最終棚卸日] IS NULL
		 THEN NULL
		 WHEN [WTA_週間管理報告書HF].[前週最終棚卸日] = [WTA_週間管理報告書HF].[前週日TO]
		 THEN NULL
		 ELSE '(' + CAST(MONTH([WTA_週間管理報告書HF].[前週最終棚卸日]) AS VARCHAR) + '/' + CAST(DAY([WTA_週間管理報告書HF].[前週最終棚卸日]) AS VARCHAR) + ')'
		 END AS 前週最終棚卸日
		,CASE WHEN [WTA_週間管理報告書HF].[前週最終棚卸日] IS NULL
		 THEN NULL
		 ELSE [WTA_週間管理報告書HF].[前週棚卸金額]
		 END AS 前週棚卸金額
		,CASE WHEN [WTA_週間管理報告書HF].[今週最終棚卸日] IS NULL
		 THEN NULL
		 WHEN [WTA_週間管理報告書HF].[今週最終棚卸日] = [WTA_週間管理報告書HF].[対象日TO]
		 THEN NULL
		 ELSE '(' + CAST(MONTH([WTA_週間管理報告書HF].[今週最終棚卸日]) AS VARCHAR) + '/' + CAST(DAY([WTA_週間管理報告書HF].[今週最終棚卸日]) AS VARCHAR) + ')'
		 END AS 今週最終棚卸日
		,CASE WHEN [WTA_週間管理報告書HF].[今週最終棚卸日] IS NULL
		 THEN NULL
		 ELSE [WTA_週間管理報告書HF].[今週棚卸金額]
		 END AS 今週棚卸金額
		,[WTA_週間管理報告書HF].[今週仕入金額] AS 今週仕入金額
		,[WTA_週間管理報告書HF].[水道光熱_単価_電気] AS 電気単価
		,[WTA_週間管理報告書HF].[水道光熱_前週使用量_電気] AS 電気使用量_前週
		,[WTA_週間管理報告書HF].[水道光熱_今週使用量_電気] AS 電気使用量_今週
		,[WTA_週間管理報告書HF].[水道光熱_前週金額_電気] AS 電気金額_前週
		,[WTA_週間管理報告書HF].[水道光熱_今週金額_電気] AS 電気金額_今週
		,[WTA_週間管理報告書HF].[水道光熱_単価_ガス] AS ガス単価
		,[WTA_週間管理報告書HF].[水道光熱_前週使用量_ガス] AS ガス使用量_前週
		,[WTA_週間管理報告書HF].[水道光熱_今週使用量_ガス] AS ガス使用量_今週
		,[WTA_週間管理報告書HF].[水道光熱_前週金額_ガス] AS ガス金額_前週
		,[WTA_週間管理報告書HF].[水道光熱_今週金額_ガス] AS ガス金額_今週
		,[WTA_週間管理報告書HF].[水道光熱_単価_水道] AS 水道単価
		,[WTA_週間管理報告書HF].[水道光熱_前週使用量_水道] AS 水道使用量_前週
		,[WTA_週間管理報告書HF].[水道光熱_今週使用量_水道] AS 水道使用量_今週
		,[WTA_週間管理報告書HF].[水道光熱_前週金額_水道] AS 水道金額_前週
		,[WTA_週間管理報告書HF].[水道光熱_今週金額_水道] AS 水道金額_今週
	FROM [WTA_週間管理報告書HF]
	LEFT JOIN [WTA_週間管理報告書MF] AS 週間管理報告書MF1 ON 週間管理報告書MF1.[SESSIONID] = [WTA_週間管理報告書HF].[SESSIONID] AND 週間管理報告書MF1.[作成日時] = [WTA_週間管理報告書HF].[作成日時] AND 週間管理報告書MF1.[企業CD] = [WTA_週間管理報告書HF].[企業CD] AND 週間管理報告書MF1.[店舗CD] = [WTA_週間管理報告書HF].[店舗CD] AND 週間管理報告書MF1.[行番号] = 1
	LEFT JOIN [WTA_週間管理報告書MF] AS 週間管理報告書MF2 ON 週間管理報告書MF2.[SESSIONID] = [WTA_週間管理報告書HF].[SESSIONID] AND 週間管理報告書MF2.[作成日時] = [WTA_週間管理報告書HF].[作成日時] AND 週間管理報告書MF2.[企業CD] = [WTA_週間管理報告書HF].[企業CD] AND 週間管理報告書MF2.[店舗CD] = [WTA_週間管理報告書HF].[店舗CD] AND 週間管理報告書MF2.[行番号] = 2
	LEFT JOIN [WTA_週間管理報告書MF] AS 週間管理報告書MF3 ON 週間管理報告書MF3.[SESSIONID] = [WTA_週間管理報告書HF].[SESSIONID] AND 週間管理報告書MF3.[作成日時] = [WTA_週間管理報告書HF].[作成日時] AND 週間管理報告書MF3.[企業CD] = [WTA_週間管理報告書HF].[企業CD] AND 週間管理報告書MF3.[店舗CD] = [WTA_週間管理報告書HF].[店舗CD] AND 週間管理報告書MF3.[行番号] = 3
	LEFT JOIN [WTA_週間管理報告書MF] AS 週間管理報告書MF4 ON 週間管理報告書MF4.[SESSIONID] = [WTA_週間管理報告書HF].[SESSIONID] AND 週間管理報告書MF4.[作成日時] = [WTA_週間管理報告書HF].[作成日時] AND 週間管理報告書MF4.[企業CD] = [WTA_週間管理報告書HF].[企業CD] AND 週間管理報告書MF4.[店舗CD] = [WTA_週間管理報告書HF].[店舗CD] AND 週間管理報告書MF4.[行番号] = 4
	LEFT JOIN [WTA_週間管理報告書MF] AS 週間管理報告書MF5 ON 週間管理報告書MF5.[SESSIONID] = [WTA_週間管理報告書HF].[SESSIONID] AND 週間管理報告書MF5.[作成日時] = [WTA_週間管理報告書HF].[作成日時] AND 週間管理報告書MF5.[企業CD] = [WTA_週間管理報告書HF].[企業CD] AND 週間管理報告書MF5.[店舗CD] = [WTA_週間管理報告書HF].[店舗CD] AND 週間管理報告書MF5.[行番号] = 5
	LEFT JOIN [WTA_週間管理報告書MF] AS 週間管理報告書MF6 ON 週間管理報告書MF6.[SESSIONID] = [WTA_週間管理報告書HF].[SESSIONID] AND 週間管理報告書MF6.[作成日時] = [WTA_週間管理報告書HF].[作成日時] AND 週間管理報告書MF6.[企業CD] = [WTA_週間管理報告書HF].[企業CD] AND 週間管理報告書MF6.[店舗CD] = [WTA_週間管理報告書HF].[店舗CD] AND 週間管理報告書MF6.[行番号] = 6
	LEFT JOIN [WTA_週間管理報告書MF] AS 週間管理報告書MF7 ON 週間管理報告書MF7.[SESSIONID] = [WTA_週間管理報告書HF].[SESSIONID] AND 週間管理報告書MF7.[作成日時] = [WTA_週間管理報告書HF].[作成日時] AND 週間管理報告書MF7.[企業CD] = [WTA_週間管理報告書HF].[企業CD] AND 週間管理報告書MF7.[店舗CD] = [WTA_週間管理報告書HF].[店舗CD] AND 週間管理報告書MF7.[行番号] = 7
	LEFT JOIN [WTA_週間管理報告書MF] AS 週間管理報告書MF8 ON 週間管理報告書MF8.[SESSIONID] = [WTA_週間管理報告書HF].[SESSIONID] AND 週間管理報告書MF8.[作成日時] = [WTA_週間管理報告書HF].[作成日時] AND 週間管理報告書MF8.[企業CD] = [WTA_週間管理報告書HF].[企業CD] AND 週間管理報告書MF8.[店舗CD] = [WTA_週間管理報告書HF].[店舗CD] AND 週間管理報告書MF8.[行番号] = 8
	LEFT JOIN [A_営業日報入力HF] AS 営業日報入力単価情報
	  ON 営業日報入力単価情報.[企業CD] = [WTA_週間管理報告書HF].[企業CD]
	 AND 営業日報入力単価情報.[店舗CD] = [WTA_週間管理報告書HF].[店舗CD]
	 AND NOT EXISTS
	(SELECT * FROM [A_営業日報入力HF]
	 WHERE [A_営業日報入力HF].[企業CD] = 営業日報入力単価情報.[企業CD]
	   AND [A_営業日報入力HF].[店舗CD] = 営業日報入力単価情報.[店舗CD]
	   AND [A_営業日報入力HF].[売上日] > 営業日報入力単価情報.[売上日]
	   AND [A_営業日報入力HF].[売上日] BETWEEN [WTA_週間管理報告書HF].[対象日FROM] AND [WTA_週間管理報告書HF].[対象日TO]
	)
	LEFT JOIN
	(SELECT [WTA_週間管理報告書HF].[企業CD], [WTA_週間管理報告書HF].[店舗CD], SUM([電気使用量]) AS 電気使用量, SUM([ガス使用量]) AS ガス使用量, SUM([水道使用量]) AS 水道使用量
	 FROM [WTA_週間管理報告書HF]
	 LEFT JOIN [A_営業日報入力HF]
	   ON [A_営業日報入力HF].[企業CD] = [WTA_週間管理報告書HF].[企業CD]
	  AND [A_営業日報入力HF].[店舗CD] = [WTA_週間管理報告書HF].[店舗CD]
	  AND [A_営業日報入力HF].[売上日] BETWEEN [WTA_週間管理報告書HF].[対象日FROM] AND [WTA_週間管理報告書HF].[対象日TO]
	WHERE [WTA_週間管理報告書HF].[SESSIONID] = @varSessionID
	  AND [WTA_週間管理報告書HF].[作成日時] = @varCreateDate
	 GROUP BY [WTA_週間管理報告書HF].[企業CD],[WTA_週間管理報告書HF].[店舗CD]
	) AS 営業日報入力今週
	  ON 営業日報入力今週.[企業CD] = [WTA_週間管理報告書HF].[企業CD]
	 AND 営業日報入力今週.[店舗CD] = [WTA_週間管理報告書HF].[店舗CD]
	LEFT JOIN
	(SELECT [WTA_週間管理報告書HF].[企業CD], [WTA_週間管理報告書HF].[店舗CD], SUM([電気使用量]) AS 電気使用量, SUM([ガス使用量]) AS ガス使用量, SUM([水道使用量]) AS 水道使用量
	 FROM [WTA_週間管理報告書HF]
	 LEFT JOIN [A_営業日報入力HF]
	   ON [A_営業日報入力HF].[企業CD] = [WTA_週間管理報告書HF].[企業CD]
	  AND [A_営業日報入力HF].[店舗CD] = [WTA_週間管理報告書HF].[店舗CD]
	  AND [A_営業日報入力HF].[売上日] BETWEEN [WTA_週間管理報告書HF].[前週日FROM] AND [WTA_週間管理報告書HF].[前週日TO]
	WHERE [WTA_週間管理報告書HF].[SESSIONID] = @varSessionID
	  AND [WTA_週間管理報告書HF].[作成日時] = @varCreateDate
	 GROUP BY [WTA_週間管理報告書HF].[企業CD],[WTA_週間管理報告書HF].[店舗CD]
	) AS 営業日報入力前週
	  ON 営業日報入力前週.[企業CD] = [WTA_週間管理報告書HF].[企業CD]
	 AND 営業日報入力前週.[店舗CD] = [WTA_週間管理報告書HF].[店舗CD]
	WHERE [WTA_週間管理報告書HF].[SESSIONID] = @varSessionID
	  AND [WTA_週間管理報告書HF].[作成日時] = @varCreateDate
	  AND [WTA_週間管理報告書HF].[店舗CD] <= (CASE WHEN [WTA_週間管理報告書HF].[出力内容] = 0 THEN 9999 ELSE 99999 END)
	  AND [WTA_週間管理報告書HF].[店舗CD] > (CASE WHEN [WTA_週間管理報告書HF].[出力内容] = 1 THEN 9999 ELSE 0 END)
	ORDER BY SHEET_KEY
	
	
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
