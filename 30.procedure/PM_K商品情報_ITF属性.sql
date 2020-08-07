if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_K商品情報_ITF属性]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_K商品情報_ITF属性]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO


CREATE PROCEDURE PM_K商品情報_ITF属性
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
 *	関数名		: dbo.PM_K商品情報_ITF属性
 *	機能概要	: 商品情報詳細で使用するプロシージャ（国分用ITF属性）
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
 *				: Rev 13.10.31 画像ファイル名 取得方法変更 by tamura
 *              : Rev 16.11.16 No.16_037 国分商品検索画面改修 by 藤本
 *              : Rev 20.7.31  No.148 商品情報検索機能の税率項目追加とデータ連携仕様改修（s-1064） by 鈴木
 ************************************************************************/
IF @varJICode = ''
	BEGIN

	SELECT
		/* 常時表示項目 */
		 [MNT_DFS画像PATH].[画像保存path]	AS [画像ファイル名]
		,[UM_K商品マスタ基本属性部].[国分商品コード]	AS [ＫＫ商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[JIコード] ELSE [UM_K商品マスタ基本属性部].[JIコード] END		AS [JIコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード]	END	AS [ＪＡＮコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカープライベートコード]	ELSE [UM_K商品マスタ基本属性部].[メーカー商品コード] END	AS [メーカー商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_漢字] + '　' + [M_DFS商品情報_基本].[商品名_長] + '　' + [M_DFS商品情報_基本].[規格_漢字] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] + '　' + [UM_K商品マスタ基本属性部].[規格漢字] END	AS [商品名(漢字)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_カナ] + '　' + [M_DFS商品情報_基本].[メーカー正式商品名_カナ] + '　' + [M_DFS商品情報_基本].[規格_カナ] ELSE [UM_K商品マスタ基本属性部].[正式商品名カナ] + '　' + [UM_K商品マスタ基本属性部].[規格カナ] END AS [商品名カナ(正式)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品カナ名_長] ELSE [UM_K商品マスタ基本属性部].[略式商品名カナ] END	AS [商品名カナ(略式)]

		/* ITF属性独自項目 */
--		,CAST(CAST(ROUND([UM_K商品マスタ営業用属性部].[受注締時刻] / 100,0,1) AS NUMERIC(2,0)) AS VARCHAR) + '：' + CAST([UM_K商品マスタ営業用属性部].[受注締時刻] % 100 AS VARCHAR) + '時受注締   ' + CAST([UM_K商品マスタ営業用属性部].[到着日数] AS VARCHAR) + '日後着' 	AS [リードタイム]
		,CASE WHEN [UM_K商品マスタ営業用属性部].[到着日数]=0 AND [UM_K商品マスタ営業用属性部].[受注締時刻]=0 THEN '' ELSE LEFT(RiGHT('000' + CONVERT(VARCHAR,[UM_K商品マスタ営業用属性部].[受注締時刻]),4),2) + '：' + RIGHT('000' + CONVERT(VARCHAR,[UM_K商品マスタ営業用属性部].[受注締時刻]),2) + '時受注締   ' + CAST([UM_K商品マスタ営業用属性部].[到着日数] AS VARCHAR) + '日後着' END 	AS [リードタイム]

		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[配送ロット] ELSE [UM_K商品マスタ基本属性部].[配送ロット] END	AS [配送ロット]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[内容物容器形態コード] ELSE [UM_K商品マスタ基本属性部].[内容物容器形態コード] END + '：' + 容器形態.名称	AS [容器形態]
		,[UM_K商品マスタ基本属性部].[国分容器コード] + CASE [UM_K商品マスタ基本属性部].[国分容器コード] WHEN '1' THEN '：ビン' WHEN '2' THEN '：缶' WHEN '3' THEN '：ペット' WHEN '4' THEN '：チューブ' WHEN '5' THEN '：カレンダー' WHEN '6' THEN '：その他' ELSE '' END	AS [国分容器形態]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_縦] ELSE [UM_K商品マスタ基本属性部].[ケース縦寸法] END	AS [ケースサイズ：縦]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_横] ELSE [UM_K商品マスタ基本属性部].[ケース横寸法] END	AS [ケースサイズ：横]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[ケース高さ寸法] END	AS [ケースサイズ：高さ]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_幅] ELSE [UM_K商品マスタ基本属性部].[バラ縦寸法] END	AS [バラサイズ：縦]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[バラ横寸法] END	AS [バラサイズ：横]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_奥行] ELSE [UM_K商品マスタ基本属性部].[バラ高さ寸法] END AS [バラサイズ：高さ]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_縦] ELSE [UM_K商品マスタ基本属性部].[ボール縦寸法] END	AS [ボールサイズ：縦]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_横] ELSE [UM_K商品マスタ基本属性部].[ボール横寸法] END	AS [ボールサイズ：横]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[ボール高さ寸法] END	AS [ボールサイズ：高さ]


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

		LEFT JOIN UM_K商品マスタ営業用属性部 ON
			(UM_K商品マスタ営業用属性部.仕入先CD = UM_K商品マスタ基本属性部.仕入先CD
			AND UM_K商品マスタ営業用属性部.JIコード = UM_K商品マスタ基本属性部.JIコード)

		LEFT JOIN M_DFS商品情報_その他 ON
			(M_DFS商品情報_その他.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_ITF ON
			(M_DFS商品情報_ITF.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN MNT_DFSマスタコードリスト AS 容器形態 ON
			(容器形態.システム識別 = 'F'
			AND 容器形態.識別CD = 0
			AND 容器形態.項目番号 = 27
			AND 容器形態.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN convert(int,M_DFS商品情報_基本.内容物容器形態コード) ELSE convert(int,UM_K商品マスタ基本属性部.内容物容器形態コード) END)

	ORDER BY
		WM_DFS検索結果.表示順

	END

ELSE
	BEGIN

	SELECT
		/* 常時表示項目 */
		 [MNT_DFS画像PATH].[画像保存path]	AS [画像ファイル名]
		,[UM_K商品マスタ基本属性部].[国分商品コード]	AS [ＫＫ商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[JIコード] ELSE	[UM_K商品マスタ基本属性部].[JIコード] END	AS [JIコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード]	END	AS [ＪＡＮコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカープライベートコード]	ELSE [UM_K商品マスタ基本属性部].[メーカー商品コード] END	AS [メーカー商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_漢字] + '　' + [M_DFS商品情報_基本].[商品名_長] + '　' + [M_DFS商品情報_基本].[規格_漢字] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] + '　' + [UM_K商品マスタ基本属性部].[規格漢字] END	AS [商品名(漢字)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[ブランド名_カナ] + '　' + [M_DFS商品情報_基本].[メーカー正式商品名_カナ] + '　' + [M_DFS商品情報_基本].[規格_カナ] ELSE [UM_K商品マスタ基本属性部].[正式商品名カナ] + '　' + [UM_K商品マスタ基本属性部].[規格カナ] END AS [商品名カナ(正式)]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品カナ名_長] ELSE [UM_K商品マスタ基本属性部].[略式商品名カナ] END	AS [商品名カナ(略式)]

		/* ITF属性独自項目 */
		,CAST(CAST(ROUND([UM_K商品マスタ営業用属性部].[受注締時刻] / 100,0,1) AS NUMERIC(2,0)) AS VARCHAR) + '：' + CAST([UM_K商品マスタ営業用属性部].[受注締時刻] % 100 AS VARCHAR) + '時受注締   ' + CAST([UM_K商品マスタ営業用属性部].[到着日数] AS VARCHAR) + '日後着' 	AS [リードタイム]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[配送ロット] ELSE [UM_K商品マスタ基本属性部].[配送ロット] END	AS [配送ロット]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[内容物容器形態コード] ELSE [UM_K商品マスタ基本属性部].[内容物容器形態コード] END + '：' + 容器形態.名称	AS [容器形態]
		,[UM_K商品マスタ基本属性部].[国分容器コード] + CASE [UM_K商品マスタ基本属性部].[国分容器コード] WHEN '1' THEN '：ビン' WHEN '2' THEN '：缶' WHEN '3' THEN '：ペット' WHEN '4' THEN '：チューブ' WHEN '5' THEN '：カレンダー' WHEN '6' THEN '：その他' ELSE '' END	AS [国分容器形態]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_縦] ELSE [UM_K商品マスタ基本属性部].[ケース縦寸法] END	AS [ケースサイズ：縦]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_横] ELSE [UM_K商品マスタ基本属性部].[ケース横寸法] END	AS [ケースサイズ：横]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[ケース高さ寸法] END	AS [ケースサイズ：高さ]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_幅] ELSE [UM_K商品マスタ基本属性部].[バラ縦寸法] END	AS [バラサイズ：縦]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[バラ横寸法] END	AS [バラサイズ：横]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_奥行] ELSE [UM_K商品マスタ基本属性部].[バラ高さ寸法] END AS [バラサイズ：高さ]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_縦] ELSE [UM_K商品マスタ基本属性部].[ボール縦寸法] END	AS [ボールサイズ：縦]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_横] ELSE [UM_K商品マスタ基本属性部].[ボール横寸法] END	AS [ボールサイズ：横]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[ボール高さ寸法] END	AS [ボールサイズ：高さ]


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

		LEFT JOIN UM_K商品マスタ営業用属性部 ON
			(UM_K商品マスタ営業用属性部.仕入先CD = UM_K商品マスタ基本属性部.仕入先CD
			AND UM_K商品マスタ営業用属性部.JIコード = UM_K商品マスタ基本属性部.JIコード)

		LEFT JOIN M_DFS商品情報_その他 ON
			(M_DFS商品情報_その他.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN M_DFS商品情報_ITF ON
			(M_DFS商品情報_ITF.JIコード = WM_DFS検索結果.JIコード)

		LEFT JOIN MNT_DFSマスタコードリスト AS 容器形態 ON
			(容器形態.システム識別 = 'F'
			AND 容器形態.識別CD = 0
			AND 容器形態.項目番号 = 27
			AND 容器形態.コード = CASE WHEN UM_K商品マスタ基本属性部.JIコード IS NULL THEN convert(int,M_DFS商品情報_基本.内容物容器形態コード) ELSE convert(int,UM_K商品マスタ基本属性部.内容物容器形態コード) END)

	ORDER BY
		WM_DFS検索結果.表示順

	END
END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO