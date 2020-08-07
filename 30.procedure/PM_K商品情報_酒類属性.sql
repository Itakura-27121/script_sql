if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_K商品情報_酒類属性]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_K商品情報_酒類属性]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO


CREATE PROCEDURE PM_K商品情報_酒類属性
	@varBaseDate varchar(10)			/* 基準日 	*/
	,@varShiiresakiCd numeric(8,0)		/* 仕入先コード */
	,@varGroupCd varchar(3)				/* グループコード 	*/
	,@varJICode varchar(2000)			/* JIコード 	*/
	,@varSessionID varchar(20)			/* セッションID */
	,@varWorkDateTime varchar(19)		/* 作成日時 	*/
	,@varKaikeiUnit varchar(2)			/* 会計単位 	*/
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PM_K商品情報_酒類属性
 *	機能概要	: 商品情報詳細で使用するプロシージャ（国分用酒類属性）
 *	引数		: varBaseDate		: 基準日
 *				: varShiiresakiCd	: 仕入先コード
 *				: varGroupCd		: グループコード
 *				: varJICode			: JIコード
 *				: varSessionID		: セッションID
 *				: varWorkDateTime	: 作成日時
 *				: varKaikeiUnit		: 会計単位
 *	戻値		: 取得データ
 *	備考		: 
 *	更新履歴	: Rev 11.10.11 新規作成 by 土井
 *				: Rev 13.09.18 「JII酒類分類」の追加、酒類分類の取得方法の変更 by 内田
 *				: Rev 13.10.31 画像ファイル名 取得方法変更 by tamura
 *              : Rev 16.11.16 No.16_037 国分商品検索画面改修 by 藤本
 *              : Rev 17.10.5  No.17_050 色(ワイン)項目の表示内容変更 by 松尾
 *              : Rev 20.7.31  No.148 商品情報検索機能の税率項目追加とデータ連携仕様改修（s-1064） by 鈴木
 ************************************************************************/
IF @varJICode = ''
	BEGIN

	SELECT
		/* 常時表示項目 */
		 [MNT_DFS画像PATH].[画像保存path]	AS [画像ファイル名]
		,[UM_K商品マスタ基本属性部].[国分商品コード]	AS [ＫＫ商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[JIコード] ELSE [UM_K商品マスタ基本属性部].[JIコード]	END	AS [JIコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード]	END	AS [ＪＡＮコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカープライベートコード]	ELSE [UM_K商品マスタ基本属性部].[メーカー商品コード] END	AS [メーカー商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_漢字] + '　' + [M_DFS商品情報_基本].[商品名_長] + '　' + [M_DFS商品情報_基本].[規格_漢字] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] + '　' + [UM_K商品マスタ基本属性部].[規格漢字] END	AS [商品名(漢字)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_カナ] + '　' + [M_DFS商品情報_基本].[メーカー正式商品名_カナ] + '　' + [M_DFS商品情報_基本].[規格_カナ] ELSE [UM_K商品マスタ基本属性部].[正式商品名カナ] + '　' + [UM_K商品マスタ基本属性部].[規格カナ] END AS [商品名カナ(正式)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品カナ名_長] ELSE [UM_K商品マスタ基本属性部].[略式商品名カナ] END	AS [商品名カナ(略式)]

		/* 酒類属性独自項目 */
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酒類分類コード大] + (CASE WHEN [酒類大分類].[名称] IS NULL THEN '' ELSE '：' + [酒類大分類].[名称] END) ELSE [UM_K商品マスタ基本属性部].[酒類分類コード大] + (CASE WHEN [酒類大分類].[名称] IS NULL THEN '' ELSE '：' + [酒類大分類].[名称] END) END	AS [酒類　味]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酒類分類コード中] + (CASE WHEN [酒類中分類].[名称] IS NULL THEN '' ELSE '：' + [酒類中分類].[名称] END) ELSE [UM_K商品マスタ基本属性部].[酒類分類コード中] + (CASE WHEN [酒類中分類].[名称] IS NULL THEN '' ELSE '：' + [酒類中分類].[名称] END) END	AS [酒類　タイプⅠ]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酒類分類コード小] + (CASE WHEN [酒類小分類].[名称] IS NULL THEN '' ELSE '：' + [酒類小分類].[名称] END) ELSE [UM_K商品マスタ基本属性部].[酒類分類コード小] + (CASE WHEN [酒類小分類].[名称] IS NULL THEN '' ELSE '：' + [酒類小分類].[名称] END) END	AS [酒類　タイプⅡ]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[アルコール分] ELSE [UM_K商品マスタ基本属性部].[アルコール度数] END	AS [アルコール度数]
		,[UM_K商品マスタ基本属性部].[酒類種別コード] + ' ' + [UM_K商品マスタ基本属性部].[酒類度数コード] + (CASE WHEN [酒類度数].[名称] IS NULL THEN '' ELSE '：' + [酒類度数].[名称] END)	AS [種別度数]
		,[M_DFS商品情報_酒類_調理_価格].[酒類分類] + (CASE WHEN [酒類JII分類].[名称] IS NULL THEN '' ELSE '：' + [酒類JII分類].[名称] END)		AS [JII酒類分類]
--		,[UM_K商品マスタ基本属性部].[エキス分]	 	AS [エキス分]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[エキス分] ELSE [UM_K商品マスタ基本属性部].[エキス分] END 			AS [エキス分]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酸度] ELSE [UM_K商品マスタ基本属性部].[酸度] END 			AS [酸度(日本酒)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[日本酒度]	ELSE [UM_K商品マスタ基本属性部].[日本酒度] END		AS [日本酒度]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[ワインカラー] + (CASE WHEN [色名称].[名称] IS NULL THEN '' ELSE '：' + [色名称].[名称] END) ELSE [UM_K商品マスタ基本属性部].[色区分] + (CASE WHEN [色名称].[名称] IS NULL THEN '' ELSE '：' + [色名称].[名称] END) END	AS [色(ワイン)]
--		,[UM_K商品マスタ基本属性部].[麹米]		AS [麹米]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[清酒麹米名] ELSE [UM_K商品マスタ基本属性部].[麹米] END 			AS [麹米]
--		,[UM_K商品マスタ基本属性部].[掛米]		AS [掛米]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[清酒掛米名] ELSE [UM_K商品マスタ基本属性部].[掛米] END 			AS [掛米]


	FROM (SELECT * FROM WM_DFS検索結果 WHERE WM_DFS検索結果.SESSIONID = @varSessionID 
			AND WM_DFS検索結果.作成日時 = @varWorkDateTime 
			AND WM_DFS検索結果.JIコード  <> ''
			AND WM_DFS検索結果.表示順 <> 0 
			AND WM_DFS検索結果.選択ﾌﾗｸﾞ = 1) WM_DFS検索結果
		
		LEFT JOIN M_DFS商品情報_基本 ON
			(M_DFS商品情報_基本.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN
			UM_K商品マスタ基本属性部
			ON  UM_K商品マスタ基本属性部.仕入先CD       = @varShiiresakiCd
			AND UM_K商品マスタ基本属性部.グループコード = @varGroupCd
			AND UM_K商品マスタ基本属性部.JIコード       = WM_DFS検索結果.JIコード

		LEFT JOIN MNT_DFS画像PATH ON
			MNT_DFS画像PATH.仕入先CD = @varShiiresakiCd
			AND WM_DFS検索結果.JIコード = MNT_DFS画像PATH.JIコード

		LEFT JOIN M_DFS商品情報_酒類_調理_価格 ON
			(M_DFS商品情報_酒類_調理_価格.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN MNT_DFSマスタコードリスト AS 酒類大分類 ON
			(酒類大分類.システム識別 = 'K'
			AND 酒類大分類.識別CD = 0
			AND 酒類大分類.項目番号 = 101
			AND 酒類大分類.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_酒類_調理_価格.酒類分類コード大 ELSE UM_K商品マスタ基本属性部.酒類分類コード大 END)

		LEFT JOIN MNT_DFSマスタコードリスト AS 酒類中分類 ON
			(酒類中分類.システム識別 = 'K'
			AND 酒類中分類.識別CD = 0
			AND 酒類中分類.項目番号 = 102
			AND 酒類中分類.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_酒類_調理_価格.酒類分類コード中 ELSE UM_K商品マスタ基本属性部.酒類分類コード中 END)

		LEFT JOIN MNT_DFSマスタコードリスト AS 酒類小分類 ON
			(酒類小分類.システム識別 = 'K'
			AND 酒類小分類.識別CD = 0
			AND 酒類小分類.項目番号 = 103
			AND 酒類小分類.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_酒類_調理_価格.酒類分類コード小 ELSE UM_K商品マスタ基本属性部.酒類分類コード小 END)

		LEFT JOIN MNT_DFSマスタコードリスト AS 酒類度数 ON
			(酒類度数.システム識別 = 'K'
			AND 酒類度数.識別CD = 0
			AND 酒類度数.項目番号 = 111
			AND 酒類度数.コード = UM_K商品マスタ基本属性部.酒類種別コード + UM_K商品マスタ基本属性部.酒類度数コード)

		LEFT JOIN MNT_DFSマスタコードリスト AS 酒類JII分類 ON
			(酒類JII分類.システム識別 = 'F'
			AND 酒類JII分類.識別CD = 0
			AND 酒類JII分類.項目番号 = 111
			AND 酒類JII分類.コード = M_DFS商品情報_酒類_調理_価格.酒類分類)

		LEFT JOIN MNT_DFSマスタコードリスト AS 色名称 ON
			(色名称.システム識別 = 'F'
			AND 色名称.識別CD = 0
			AND 色名称.項目番号 = 114
			AND 色名称.コード = CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[ワインカラー] ELSE [UM_K商品マスタ基本属性部].[色区分] END)

	ORDER BY
		WM_DFS検索結果.表示順

	END

ELSE
	BEGIN

	SELECT
		/* 常時表示項目 */
		 [MNT_DFS画像PATH].[画像保存path]	AS [画像ファイル名]
		,[UM_K商品マスタ基本属性部].[国分商品コード]	AS [ＫＫ商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[JIコード] ELSE [UM_K商品マスタ基本属性部].[JIコード]	END	AS [JIコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード]	END	AS [ＪＡＮコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカープライベートコード]	ELSE [UM_K商品マスタ基本属性部].[メーカー商品コード] END	AS [メーカー商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_漢字] + '　' + [M_DFS商品情報_基本].[商品名_長] + '　' + [M_DFS商品情報_基本].[規格_漢字] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] + '　' + [UM_K商品マスタ基本属性部].[規格漢字] END	AS [商品名(漢字)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_カナ] + '　' + [M_DFS商品情報_基本].[メーカー正式商品名_カナ] + '　' + [M_DFS商品情報_基本].[規格_カナ] ELSE [UM_K商品マスタ基本属性部].[正式商品名カナ] + '　' + [UM_K商品マスタ基本属性部].[規格カナ] END AS [商品名カナ(正式)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品カナ名_長] ELSE [UM_K商品マスタ基本属性部].[略式商品名カナ] END	AS [商品名カナ(略式)]

		/* 酒類属性独自項目 */
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酒類分類コード大] + (CASE WHEN [酒類大分類].[名称] IS NULL THEN '' ELSE '：' + [酒類大分類].[名称] END) ELSE [UM_K商品マスタ基本属性部].[酒類分類コード大] + (CASE WHEN [酒類大分類].[名称] IS NULL THEN '' ELSE '：' + [酒類大分類].[名称] END) END	AS [酒類　味]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酒類分類コード中] + (CASE WHEN [酒類中分類].[名称] IS NULL THEN '' ELSE '：' + [酒類中分類].[名称] END) ELSE [UM_K商品マスタ基本属性部].[酒類分類コード中] + (CASE WHEN [酒類中分類].[名称] IS NULL THEN '' ELSE '：' + [酒類中分類].[名称] END) END	AS [酒類　タイプⅠ]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酒類分類コード小] + (CASE WHEN [酒類小分類].[名称] IS NULL THEN '' ELSE '：' + [酒類小分類].[名称] END) ELSE [UM_K商品マスタ基本属性部].[酒類分類コード小] + (CASE WHEN [酒類小分類].[名称] IS NULL THEN '' ELSE '：' + [酒類小分類].[名称] END) END	AS [酒類　タイプⅡ]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[アルコール分] ELSE [UM_K商品マスタ基本属性部].[アルコール度数] END	AS [アルコール度数]
		,[UM_K商品マスタ基本属性部].[酒類種別コード] + ' ' + [UM_K商品マスタ基本属性部].[酒類度数コード] + (CASE WHEN [酒類度数].[名称] IS NULL THEN '' ELSE '：' + [酒類度数].[名称] END)	AS [種別度数]
		,[M_DFS商品情報_酒類_調理_価格].[酒類分類] + (CASE WHEN [酒類JII分類].[名称] IS NULL THEN '' ELSE '：' + [酒類JII分類].[名称] END)		AS [JII酒類分類]
		,[UM_K商品マスタ基本属性部].[エキス分]	 	AS [エキス分]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酸度] ELSE [UM_K商品マスタ基本属性部].[酸度] END 			AS [酸度(日本酒)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[日本酒度]	ELSE [UM_K商品マスタ基本属性部].[日本酒度] END		AS [日本酒度]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[ワインカラー] + (CASE WHEN [色名称].[名称] IS NULL THEN '' ELSE '：' + [色名称].[名称] END) ELSE [UM_K商品マスタ基本属性部].[色区分] + (CASE WHEN [色名称].[名称] IS NULL THEN '' ELSE '：' + [色名称].[名称] END) END	AS [色(ワイン)]
		,[UM_K商品マスタ基本属性部].[麹米]		AS [麹米]
		,[UM_K商品マスタ基本属性部].[掛米]		AS [掛米]


	FROM (SELECT * FROM WM_DFS検索結果 WHERE WM_DFS検索結果.SESSIONID = @varSessionID 
			AND WM_DFS検索結果.作成日時 = @varWorkDateTime 
			AND WM_DFS検索結果.JIコード = @varJICode) WM_DFS検索結果
		
		LEFT JOIN M_DFS商品情報_基本 ON
			(M_DFS商品情報_基本.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN
			UM_K商品マスタ基本属性部
			ON  UM_K商品マスタ基本属性部.仕入先CD       = @varShiiresakiCd
			AND UM_K商品マスタ基本属性部.グループコード = @varGroupCd
			AND UM_K商品マスタ基本属性部.JIコード       = WM_DFS検索結果.JIコード

		LEFT JOIN MNT_DFS画像PATH ON
			MNT_DFS画像PATH.仕入先CD = @varShiiresakiCd
			AND WM_DFS検索結果.JIコード = MNT_DFS画像PATH.JIコード

		LEFT JOIN M_DFS商品情報_酒類_調理_価格 ON
			(M_DFS商品情報_酒類_調理_価格.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN MNT_DFSマスタコードリスト AS 酒類大分類 ON
			(酒類大分類.システム識別 = 'K'
			AND 酒類大分類.識別CD = 0
			AND 酒類大分類.項目番号 = 101
			AND 酒類大分類.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_酒類_調理_価格.酒類分類コード大 ELSE UM_K商品マスタ基本属性部.酒類分類コード大 END)

		LEFT JOIN MNT_DFSマスタコードリスト AS 酒類中分類 ON
			(酒類中分類.システム識別 = 'K'
			AND 酒類中分類.識別CD = 0
			AND 酒類中分類.項目番号 = 102
			AND 酒類中分類.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_酒類_調理_価格.酒類分類コード中 ELSE UM_K商品マスタ基本属性部.酒類分類コード中 END)

		LEFT JOIN MNT_DFSマスタコードリスト AS 酒類小分類 ON
			(酒類小分類.システム識別 = 'K'
			AND 酒類小分類.識別CD = 0
			AND 酒類小分類.項目番号 = 103
			AND 酒類小分類.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN M_DFS商品情報_酒類_調理_価格.酒類分類コード小 ELSE UM_K商品マスタ基本属性部.酒類分類コード小 END)

		LEFT JOIN MNT_DFSマスタコードリスト AS 酒類度数 ON
			(酒類度数.システム識別 = 'K'
			AND 酒類度数.識別CD = 0
			AND 酒類度数.項目番号 = 111
			AND 酒類度数.コード = UM_K商品マスタ基本属性部.酒類種別コード + UM_K商品マスタ基本属性部.酒類度数コード)

		LEFT JOIN MNT_DFSマスタコードリスト AS 酒類JII分類 ON
			(酒類JII分類.システム識別 = 'F'
			AND 酒類JII分類.識別CD = 0
			AND 酒類JII分類.項目番号 = 111
			AND 酒類JII分類.コード = M_DFS商品情報_酒類_調理_価格.酒類分類)

		LEFT JOIN MNT_DFSマスタコードリスト AS 色名称 ON
			(色名称.システム識別 = 'F'
			AND 色名称.識別CD = 0
			AND 色名称.項目番号 = 114
			AND 色名称.コード = CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[ワインカラー] ELSE [UM_K商品マスタ基本属性部].[色区分] END)

	ORDER BY
		WM_DFS検索結果.表示順

	END

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
