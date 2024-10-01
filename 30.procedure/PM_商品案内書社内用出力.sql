if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_商品案内書社内用出力]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_商品案内書社内用出力]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PM_商品案内書社内用出力
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
	,@varKijunbi varchar(8)				/* 基準日 */
	,@varKaikeiTani varchar(2)			/* 会計単位 */
	,@varJICode varchar(8)				/* JIコード */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PM_商品案内書社内用出力
 *	機能概要	: 商品案内書・社内用の出力で使用するプロシージャ
 *	引数		: varSessionID		: セッションID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *				: varKijunbi		: 基準日
 *				: varKaikeiTani		: 会計単位
 *				: varJICode			: JIコード
 *	戻値		: 成否
 *	備考		: 
 *	更新履歴	: Rev 11.9.20 新規作成 by 吉村
 *				: Rev 12.5.14 JIコード指定時は出力順を加味しないよう修正 by 鈴木
 *				: Rev 13.10.31 新ﾌｫｰﾏｯﾄ対応(GTIN、発売日、発売地区、酒類属性 項目追加)、画像ファイル名 取得方法変更 by tamura
 *				: Rev 14.3.18 ブランド名、商品名の順序を変更 by 鈴木
 *				: Rev 17.2.28  国分商品情報無し時に「品質管理表示方法」が誤っている不具合修正 by 鈴木
 *				: Rev 17.6.9   No.17_032  国分商品情報検索改修（営業問合先）出力内容変更 by 西野
 *				: Rev 17.10.5   No.17_050  箱代・瓶樽代のデータ型を修正・「ケース重量基準」追加・ｵｰﾌﾟﾝ価格表示対応 by 松尾
 *				: Rev 17.11.21 No.17_065 「 荷合せ」項目の追加・新旧価格項目統一により分岐の追加・「アレルゲン」等の項目を削除 by 矢俣
 *  			: Rev 19.01.31 No.18_050 国分様商品情報検索機能改修(s-892) by 松尾み
 *              : Rev 20.8.21  No.148 商品情報検索機能の税率項目追加とデータ連携仕様改修（s-1064） グループコード対応 by 鈴木
 *              : Rev 21.12.14 No.210 商品情報検索機能のPBサイン仕様改修（s-1088） by 鈴木
 *              : Rev 24.9.27 V2A9-1079 商品情報検索システム PB商品項目の定義変更対応（s-1351） by 村山
 ************************************************************************/
DECLARE @return_value		int
DECLARE @varKaikeiTaniNm	varchar(40)
	
	-- PWUM_K商品SPスペックリスト作成 呼び出し
	EXEC @return_value = [dbo].[PWUM_K商品SPスペックリスト作成] @varSessionID, @varCreateDate, @varShiiresakiCd
	
	IF @return_value <> 0 GOTO Error_Exit
	IF @@error <> 0 GOTO Error_Exit
	
	SELECT
		@varKaikeiTaniNm = [会計単位名]
	FROM [UM_K会計単位マスタ]
	WHERE [仕入先CD]= @varShiiresakiCd
	  AND [会計単位] = @varKaikeiTani
	
	IF @return_value <> 0 GOTO Error_Exit
	IF @@error <> 0 GOTO Error_Exit

	SELECT
		 [WM_DFS検索結果].[JIコード] AS JIコード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード] END AS [JANコード]
		/* Rev 13.10.31 変更内容 sta */
		,[MNT_DFS画像PATH].[画像保存path]	AS [外観画像]
		/* Rev 13.10.31 変更内容 end */
		,LEFT(CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品名_長] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] END, 8) AS [シート名]
		,@varKaikeiTani AS [会計単位]
		,@varKaikeiTaniNm AS [会計単位名]
		,LEFT(@varKijunbi, 4) + '/' + SUBSTRING(@varKijunbi, 5, 2) + '/' + SUBSTRING(@varKijunbi, 7, 2) AS [基準日]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CASE WHEN ([M_DFS商品情報_基本].[メーカー終売日] = '' OR [M_DFS商品情報_基本].[メーカー終売日] > @varKijunbi) THEN '' ELSE '終売' END
			ELSE CASE WHEN ([UM_K商品マスタ基本属性部].[終売年月日] = '' OR [UM_K商品マスタ基本属性部].[終売年月日] > @varKijunbi) THEN '' ELSE '終売' END
		 END AS [終売]
		,[UM_K商品マスタ基本属性部].[国分商品コード] AS [KK商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカープライベートコード] ELSE [UM_K商品マスタ基本属性部].[メーカー商品コード] END AS [メーカー商品コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [ブランド名_漢字] + ' ' + [M_DFS商品情報_基本].[商品名_長] + ' ' + [規格_漢字] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] + ' ' + [規格漢字] END AS [商品名]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [ブランド名_カナ] + ' ' + [M_DFS商品情報_基本].[メーカー正式商品名_カナ] + ' ' + [規格_カナ] ELSE [UM_K商品マスタ基本属性部].[正式商品名カナ] + ' ' + [規格カナ] END AS [正式商品名カナ]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品カナ名_長] ELSE [UM_K商品マスタ基本属性部].[略式商品名カナ] END AS [略式商品名カナ]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CAST([M_DFS商品情報_基本].[内容量] AS VARCHAR) + IsNull((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=25 AND コード = [M_DFS商品情報_基本].[内容量単位コード]), '')
			ELSE CAST([UM_K商品マスタ基本属性部].[総内容量] AS VARCHAR) + IsNull((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=25 AND コード = [UM_K商品マスタ基本属性部].[総内容量単位コード]), '')
		 END AS [総内容量]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=26 AND コード = [M_DFS商品情報_基本].[内容物容器形態コード])
			ELSE (CASE WHEN ISNULL([UM_K商品マスタ基本属性部].[内容物容器形態コード], '') = ''
				THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=44 AND コード = [UM_K商品マスタ基本属性部].[国分容器コード])
				ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=26 AND コード = [UM_K商品マスタ基本属性部].[内容物容器形態コード]) END)
		 END AS [容器形態]
		,[M_DFS商品情報_基本].[固形量] AS [固形量]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_単品入数] ELSE [UM_K商品マスタ基本属性部].[入数] END AS [入数]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CAST([M_DFS商品情報_ITF].[パック_中装_単品入数] AS VARCHAR) + '×' + CAST([M_DFS商品情報_ITF].[ボール数] AS VARCHAR) + '　(荷合せは' + CAST([M_DFS商品情報_ITF].[荷合せ数] AS VARCHAR) + ')'
			ELSE CAST([UM_K商品マスタ基本属性部].[ボール内入数] AS VARCHAR) + '×' + CAST([UM_K商品マスタ基本属性部].[ボール数] AS VARCHAR) + '　(荷合せは' + CAST([UM_K商品マスタ基本属性部].[荷合せ数] AS VARCHAR) + ')'
		 END AS [荷姿]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=51 AND コード = [M_DFS商品情報_品質_詳細1].[製造年月日・賞味期限表示方法])
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=51 AND コード = [UM_K商品マスタ基本属性部].[製造年月日・賞味期限表示方法])
		 END AS [品質管理表示方法]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CAST([M_DFS商品情報_品質_詳細1].[品質保証期間値] AS VARCHAR) + (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=33 AND コード = [M_DFS商品情報_品質_詳細1].[品質保証期間単位コード])
			ELSE CAST([UM_K商品マスタ基本属性部].[鮮度管理基準期間] AS VARCHAR) + (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=49 AND コード = [UM_K商品マスタ基本属性部].[鮮度管理基準区分])
		 END AS [品質管理表示期間]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (CASE WHEN [M_DFS商品情報_基本].[定貫/不定貫フラグ] = '2' THEN '不定貫' ELSE '' END) 
			ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[不定貫サイン] = '5' THEN '不定貫' ELSE '' END)
		 END AS [不定貫サイン]

--ここから分岐編集開始(新・旧分岐)
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN NULL 
			ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi)
					THEN CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_ケース単価優先サイン] = '1' 
						THEN [UM_K商品マスタ仕入先別属性部].[新_ケース仕入単価]
						ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ仕入単価]
						END
					ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[旧_ケース単価優先サイン] = '1'
						THEN [UM_K商品マスタ仕入先別属性部].[旧_ケース仕入単価]
						ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ仕入単価]
						END
					END
		END AS [仕入単価]

		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN NULL 
			ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi)
					THEN CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_ケース単価優先サイン] = '1'
						THEN [UM_K商品マスタ仕入先別属性部].[新_ケース会員店単価]
						ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ会員店単価]
						END
					ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[旧_ケース単価優先サイン] = '1'
						THEN [UM_K商品マスタ仕入先別属性部].[旧_ケース会員店単価]
						ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ会員店単価]
						END
					END
		END AS [会員店単価]

		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN NULL 
			ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi)
					THEN CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_ケース単価優先サイン] = '1'
						THEN [UM_K商品マスタ仕入先別属性部].[新_ケース大卸単価]
						ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ大卸単価]
						END
					ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[旧_ケース単価優先サイン] = '1'
						THEN [UM_K商品マスタ仕入先別属性部].[旧_ケース大卸単価]
						ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ大卸単価]
						END
					END
		END AS [大卸単価]

		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN NULL 
			ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi)
					THEN CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_ケース単価優先サイン] = '1'
						THEN [UM_K商品マスタ仕入先別属性部].[新_ケース卸単価]
						ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ卸単価]
						END
					ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[旧_ケース単価優先サイン] = '1'
						THEN [UM_K商品マスタ仕入先別属性部].[旧_ケース卸単価]
						ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ卸単価]
						END
					END
		END AS [卸単価]

		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN NULL 
			ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi)
					THEN CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_ケース単価優先サイン] = '1'
						THEN [UM_K商品マスタ仕入先別属性部].[新_ケース単価５]
						ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ単価５]
						END
					ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[旧_ケース単価優先サイン] = '1'
						THEN [UM_K商品マスタ仕入先別属性部].[旧_ケース単価５]
						ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ単価５]
						END
					END
		END AS [単価５]

		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN NULL 
			ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi)
					THEN CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_ケース単価優先サイン] = '1'
						THEN [UM_K商品マスタ仕入先別属性部].[新_ケース単価６]
						ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ単価６]
						END
					ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[旧_ケース単価優先サイン] = '1'
						THEN [UM_K商品マスタ仕入先別属性部].[旧_ケース単価６]
						ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ単価６]
						END
					END
		END AS [単価６]

		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN '' 
			ELSE CASE WHEN NOT [UM_K商品マスタ基本属性部].[JIコード] IS NULL
					THEN CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日], '') <= @varKijunbi) AND ISNULL([UM_K商品マスタ仕入先別属性部].[新_バラ小売単価], 0) <> 0
						THEN dbo.fn_FormatNumeric([UM_K商品マスタ仕入先別属性部].[新_バラ小売単価])
						ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日], '') > @varKijunbi) AND ISNULL([UM_K商品マスタ仕入先別属性部].[旧_バラ小売単価], 0) <> 0
							THEN dbo.fn_FormatNumeric([UM_K商品マスタ仕入先別属性部].[旧_バラ小売単価])
							ELSE CASE WHEN (ISNULL([UM_K商品マスタ基本属性部].[新メーカー希望小売価格適用開始日], '') <= @varKijunbi)
								THEN CASE WHEN [UM_K商品マスタ基本属性部].[新オープン価格フラグ] = '1'
									THEN 'ｵｰﾌﾟﾝ価格' ELSE dbo.fn_FormatNumeric([UM_K商品マスタ基本属性部].[新メーカー希望小売バラ価格])
								END
								ELSE CASE WHEN [UM_K商品マスタ基本属性部].[旧オープン価格フラグ] = '1'
									THEN 'ｵｰﾌﾟﾝ価格' ELSE dbo.fn_FormatNumeric([UM_K商品マスタ基本属性部].[旧メーカー希望小売バラ価格])
								END
							END
						END
					END
					ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[JIコード] IS NULL
						THEN ''
						ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[オープン価格サイン] = '1'
							THEN 'ｵｰﾌﾟﾝ価格'
							ELSE CASE WHEN (ISNULL([M_DFS商品情報_酒類_調理_価格].[新価格適用日], '') <= @varKijunbi)
								THEN dbo.fn_FormatNumeric([M_DFS商品情報_酒類_調理_価格].[メーカー希望小売価格])
								ELSE dbo.fn_FormatNumeric([M_DFS商品情報_酒類_調理_価格].[旧小売価格])
							END
						END
					END
				END
		END AS [小売単価]

		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN '' 
			ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi)
					THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=4 AND 項目番号=30 AND コード = [UM_K商品マスタ仕入先別属性部].[新_商品税区分])
				ELSE
					 (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=4 AND 項目番号=56 AND コード = [UM_K商品マスタ仕入先別属性部].[旧_商品税区分])
				END
		END AS [商品税区分]

		,CASE [UM_K商品マスタ基本属性部].[ケース重量基準サイン] WHEN 'A' THEN '実測値' WHEN 'B' THEN '加重平均値' WHEN 'C' THEN 'みなし値' ELSE '' END AS [ケース重量基準]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_縦] ELSE [UM_K商品マスタ基本属性部].[ケース縦寸法] END AS [ケース縦寸法]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_横] ELSE [UM_K商品マスタ基本属性部].[ケース横寸法] END AS [ケース横寸法]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[ケース高さ寸法] END AS [ケース高さ寸法]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_重量] ELSE [UM_K商品マスタ基本属性部].[ケース重量] END AS [ケース重量]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_縦] ELSE [UM_K商品マスタ基本属性部].[ボール縦寸法] END AS [ボール縦寸法]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_横] ELSE [UM_K商品マスタ基本属性部].[ボール横寸法] END AS [ボール横寸法]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[ボール高さ寸法] END AS [ボール高さ寸法]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_重量] ELSE [UM_K商品マスタ基本属性部].[ボール重量] END AS [ボール重量]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_奥行] ELSE [UM_K商品マスタ基本属性部].[バラ縦寸法] END AS [バラ縦寸法]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_幅] ELSE [UM_K商品マスタ基本属性部].[バラ横寸法] END AS [バラ横寸法]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[バラ高さ寸法] END AS [バラ高さ寸法]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[総重量] ELSE [UM_K商品マスタ基本属性部].[バラ重量] END AS [バラ重量]
		,CASE WHEN [UM_K商品マスタ営業用属性部].[受注締時刻] = 0 AND [UM_K商品マスタ営業用属性部].[到着日数] = 0
			THEN ''
			ELSE CAST(CAST(ROUND([UM_K商品マスタ営業用属性部].[受注締時刻] / 100,0,1) AS NUMERIC(2,0)) AS VARCHAR) + '：' + RIGHT('00' + CAST([UM_K商品マスタ営業用属性部].[受注締時刻] AS VARCHAR), 2) + ' 時受注締 ' + CAST([UM_K商品マスタ営業用属性部].[到着日数] AS VARCHAR) + ' 日後着'
		 END AS [リードタイム]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[配送ロット] ELSE [UM_K商品マスタ基本属性部].[配送ロット] END AS [配送ロット]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (CASE WHEN [M_DFS商品情報_基本].[原産国コード] IS NULL THEN [M_DFS商品情報_基本].[原産国] ELSE J_原産国.[原産国] END) + ' ' + ISNULL(J_都道府県.[都道府県],'')
			ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[原産国コード] IS NULL THEN [UM_K商品マスタ基本属性部].[原産国] ELSE K_原産国.[原産国] END) + ' ' + ISNULL(K_都道府県.[都道府県], '')
		 END AS [原産国_県]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=377 AND コード = [M_DFS商品情報_品質一般].[米トレーサビリティ対象区分]) AS [米トレーサビリティ対象区分]
		,REPLACE([M_DFS商品情報_品質一般].[伝達義務対象原材料名],'$','、') AS [伝達義務対象原材料名]
		,REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE([M_DFS商品情報_品質一般].[産地情報伝達方法],'$','、'),'0','商品パッケージ '),'1','Ｗｅｂサイト '),'2','お客さま相談室 '),'3','出荷伝票 '),'4','規格書・仕様書 '),'9','その他 ') AS [産地情報伝達方法]
		,REPLACE([M_DFS商品情報_品質一般].[米原料産地情報],'$','、') AS [米原料産地情報]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_基本].[カテゴリーコード_大]+[M_DFS商品情報_基本].[カテゴリーコード_中]+[M_DFS商品情報_基本].[カテゴリーコード_小] 
			ELSE [UM_K商品マスタ基本属性部].[カテゴリーコード大]+カテゴリーコード中+カテゴリーコード小
		 END AS [カテゴリーコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (CASE WHEN J_小カテゴリ.[分類名称] IS NULL THEN (CASE WHEN J_中カテゴリ.[分類名称] IS NULL THEN J_大カテゴリ.[分類名称] ELSE J_中カテゴリ.[分類名称] END) ELSE J_小カテゴリ.[分類名称] END)
			ELSE (CASE WHEN K_小カテゴリ.[分類名称] IS NULL THEN (CASE WHEN K_中カテゴリ.[分類名称] IS NULL THEN K_大カテゴリ.[分類名称] ELSE K_中カテゴリ.[分類名称] END) ELSE K_小カテゴリ.[分類名称] END)
		 END AS [カテゴリー名称]
		,[UM_K商品マスタ基本属性部].[統計コード] AS [統計コード]
		,[UM_K統計マスタ].[統計漢字名称] AS [統計名称]
		,[UM_K商品マスタ会計単位別属性部].[ローカル統計コード] AS [ローカル統計コード]
		,[UM_K商品マスタ基本属性部].[メーカーコード] AS [メーカーコード]
		,[UM_Kメーカーマスタ].[メーカー漢字名称] AS [メーカー名]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi) THEN [UM_K商品マスタ仕入先別属性部].[新_仕入先コード] ELSE [UM_K商品マスタ仕入先別属性部].[旧_仕入先コード] END END AS [仕入先コード]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN '' 
			ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi) 
					THEN (CASE WHEN (ISNULL(新仕入先.[新_適用開始日],'') <= @varKijunbi) THEN 新仕入先.[新_社名・屋号漢字]+' '+新仕入先.[新_口座細分名漢字] ELSE 新仕入先.[旧_社名・屋号漢字]+' '+新仕入先.[旧_口座細分名漢字] END)
					ELSE (CASE WHEN (ISNULL(旧仕入先.[新_適用開始日],'') <= @varKijunbi) THEN 旧仕入先.[新_社名・屋号漢字]+' '+旧仕入先.[新_口座細分名漢字] ELSE 旧仕入先.[旧_社名・屋号漢字]+' '+旧仕入先.[旧_口座細分名漢字] END)
				END 
		END AS [仕入先名]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN '' 
			ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi) 
					THEN 新仕入先.営業問合せ先部署名 + NCHAR(10)
					     + (CASE WHEN LEN(新仕入先.[営業問合せ先郵便番号]) > 3 THEN LEFT(新仕入先.[営業問合せ先郵便番号], 3) + '-' + SUBSTRING(新仕入先.[営業問合せ先郵便番号], 4, LEN(新仕入先.[営業問合せ先郵便番号])-3) ELSE 新仕入先.[営業問合せ先郵便番号] END) + NCHAR(10) 
					     + 新仕入先.[営業問合せ先住所] + NCHAR(10) + (CASE WHEN ISNULL(新仕入先.[営業問合せ先電話番号],'') <> '' THEN 'TEL:' + 新仕入先.[営業問合せ先電話番号]  ELSE '' END)
					ELSE 旧仕入先.営業問合せ先部署名 + NCHAR(10)
					     + (CASE WHEN LEN(旧仕入先.[営業問合せ先郵便番号]) > 3 THEN LEFT(旧仕入先.[営業問合せ先郵便番号], 3) + '-' + SUBSTRING(旧仕入先.[営業問合せ先郵便番号], 4, LEN(旧仕入先.[営業問合せ先郵便番号])-3) ELSE 旧仕入先.[営業問合せ先郵便番号] END) + NCHAR(10)
					     + 旧仕入先.[営業問合せ先住所] + NCHAR(10) + (CASE WHEN ISNULL(旧仕入先.[営業問合せ先電話番号],'') <> '' THEN 'TEL:' + 旧仕入先.[営業問合せ先電話番号]  ELSE '' END)  
				END
		END AS [営業問合せ先]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_品質_表示2].[一括表示：原材料名] ELSE [UM_K商品マスタ営業用属性部].[原材料・添加物] END AS [原材料_添加物]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_基本].[商品特徴_フル] 
			ELSE (CASE WHEN ISNULL([UM_K商品マスタ営業用属性部].[メーカー商品コメント], '') = '' THEN [UM_K商品マスタ営業用属性部].[ＭＤ商品コメント] ELSE [UM_K商品マスタ営業用属性部].[メーカー商品コメント] END)
		 END AS [商品コメント]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[ＰＯＰコメント] ELSE [UM_K商品マスタ営業用属性部].[ＰＯＰコメント] END AS [ＰＯＰコメント]
		,LEN(CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[ＰＯＰコメント] ELSE [UM_K商品マスタ営業用属性部].[ＰＯＰコメント] END) AS ＰＯＰコメント文字数
		,[UM_K商品マスタ営業用属性部].[ＭＤコメント] AS [MDコメント]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=4 AND コード = [M_DFS商品情報_酒類_調理_価格].[揚げる]) AS [揚げる]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=5 AND コード = [M_DFS商品情報_酒類_調理_価格].[電子レンジ]) AS [電子レンジ]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=6 AND コード = [M_DFS商品情報_酒類_調理_価格].[フライパン]) AS [フライパン]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=7 AND コード = [M_DFS商品情報_酒類_調理_価格].[湯煎]) AS [湯煎]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=8 AND コード = [M_DFS商品情報_酒類_調理_価格].[コンベクションオーブン]) AS [コンベクションオーブン]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=9 AND コード = [M_DFS商品情報_酒類_調理_価格].[蒸す]) AS [蒸す]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=10 AND コード = [M_DFS商品情報_酒類_調理_価格].[煮る]) AS [煮る]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=11 AND コード = [M_DFS商品情報_酒類_調理_価格].[流水解凍]) AS [流水解凍]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=12 AND コード = [M_DFS商品情報_酒類_調理_価格].[自然解凍]) AS [自然解凍]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=13 AND コード = [M_DFS商品情報_酒類_調理_価格].[オーブントースター]) AS [オーブントースター]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=14 AND コード = [M_DFS商品情報_酒類_調理_価格].[冷蔵庫解凍]) AS [冷蔵庫解凍]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=15 AND コード = [M_DFS商品情報_酒類_調理_価格].[希釈]) AS [希釈]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=28 AND コード = [M_DFS商品情報_品質_詳細1].[保存時温度帯区分]) 
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=28 AND コード = [UM_K商品マスタ基本属性部].[保存方法])
		 END AS [保存方法]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CASE [M_DFS商品情報_基本].[業務用区分] WHEN '2' THEN '業務用' WHEN '3' THEN '業務用小売' ELSE '家庭用' END
			ELSE CASE [UM_K商品マスタ基本属性部].[業務・家庭用区分] WHEN '1' THEN '業務用' WHEN '2' THEN '業務用小売' ELSE '家庭用' END
		 END AS [業務・家庭用区分]
		,ISNULL([SPスペック出力用1],'') + ISNULL([SPスペック出力用2],'') + ISNULL([SPスペック出力用3],'') + ISNULL([SPスペック出力用4],'') + ISNULL([SPスペック出力用5],'') + ISNULL([SPスペック出力用6],'') + ISNULL([SPスペック出力用7],'')
		 + ISNULL([SPスペック出力用8],'') + ISNULL([SPスペック出力用9],'') + ISNULL([SPスペック出力用10],'') + ISNULL([SPスペック出力用11],'') + ISNULL([SPスペック出力用12],'') + ISNULL([SPスペック出力用13],'') + ISNULL([SPスペック出力用14],'') AS [ＳＰスペック]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CASE WHEN LEN([M_DFS商品情報_基本].[メーカー終売日])=8 THEN SUBSTRING([M_DFS商品情報_基本].[メーカー終売日],1,4) + '/' + SUBSTRING([M_DFS商品情報_基本].[メーカー終売日],5,2) + '/' + SUBSTRING([M_DFS商品情報_基本].[メーカー終売日],7,2) ELSE '' END
			ELSE CASE WHEN LEN([UM_K商品マスタ基本属性部].[終売年月日])=8 THEN SUBSTRING([UM_K商品マスタ基本属性部].[終売年月日],1,4) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[終売年月日],5,2) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[終売年月日],7,2) ELSE '' END
		 END AS [終売年月日]
		,[UM_K仕入割戻マスタ].[リベート対象チャネル] AS [リベート対象チャネル]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=5 AND 項目番号=5 AND コード = [UM_K仕入割戻マスタ].[リベート対象チャネル]) AS [チャネル]
		,[UM_K仕入割戻マスタ].[リベート基準値（％）] AS [仕入割戻_率]
		,[UM_K仕入割戻マスタ].[リベート基準値（バラ）] AS [仕入割戻_単価]
		/* Rev 13.10.31 追加内容 start */
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ITFコード] ELSE [UM_K商品マスタ基本属性部].[ITFコード] END	AS [GTINコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ＳＤＰコード] ELSE [UM_K商品マスタ基本属性部].[SDP商品コード] END	AS [SDPコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_基本].[メーカー発売日]<>'' THEN SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],1,4) + '年' + SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],5,2) + '月' + SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],7,2) + '日' Else '' End) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[発売年月日]<>'' Then + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],1,4) + '年' + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],5,2) + '月' + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],7,2) + '日' Else '' End) END	AS [発売日]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[販売エリア] ELSE [UM_K商品マスタ営業用属性部].[発売地区] END	AS [発売地区]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN NULL 
			ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi) 
					THEN [UM_K商品マスタ仕入先別属性部].[新_バラ仕入単価]  - [UM_K仕入割戻マスタ].[リベート基準値（バラ）] - ([UM_K商品マスタ仕入先別属性部].[新_バラ仕入単価] * [UM_K仕入割戻マスタ].[リベート基準値（％）] /100)
					ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ仕入単価]  - [UM_K仕入割戻マスタ].[リベート基準値（バラ）] - ([UM_K商品マスタ仕入先別属性部].[旧_バラ仕入単価] * [UM_K仕入割戻マスタ].[リベート基準値（％）] /100)
				END
		END AS [管理仕入価格_基本のみ]
		
		/* 酒類属性独自項目 */
		,[UM_K商品マスタ基本属性部].[酒類種別コード] + ' ' + [UM_K商品マスタ基本属性部].[酒類度数コード] + (CASE WHEN [酒類度数].[名称] IS NULL THEN '' ELSE ' ' + [酒類度数].[名称] END)	AS [酒類属性：種別度数]
		,[M_DFS商品情報_酒類_調理_価格].[酒類分類] + (CASE WHEN [酒類JII分類].[名称] IS NULL THEN '' ELSE ' ' + [酒類JII分類].[名称] END)		AS [酒類属性：JII酒類分類]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酒類分類コード大] + (CASE WHEN [酒類大分類].[名称] IS NULL THEN '' ELSE ' ' + [酒類大分類].[名称] END) ELSE [UM_K商品マスタ基本属性部].[酒類分類コード大] + (CASE WHEN [酒類大分類].[名称] IS NULL THEN '' ELSE '：' + [酒類大分類].[名称] END) END	AS [酒類属性：味]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酒類分類コード中] + (CASE WHEN [酒類中分類].[名称] IS NULL THEN '' ELSE ' ' + [酒類中分類].[名称] END) ELSE [UM_K商品マスタ基本属性部].[酒類分類コード中] + (CASE WHEN [酒類中分類].[名称] IS NULL THEN '' ELSE '：' + [酒類中分類].[名称] END) END	AS [酒類属性：タイプⅠ]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酒類分類コード小] + (CASE WHEN [酒類小分類].[名称] IS NULL THEN '' ELSE ' ' + [酒類小分類].[名称] END) ELSE [UM_K商品マスタ基本属性部].[酒類分類コード小] + (CASE WHEN [酒類小分類].[名称] IS NULL THEN '' ELSE '：' + [酒類小分類].[名称] END) END	AS [酒類属性：タイプⅡ]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CAST([M_DFS商品情報_酒類_調理_価格].[エキス分] AS VARCHAR) ELSE CAST([UM_K商品マスタ基本属性部].[エキス分] AS VARCHAR) END 			AS [酒類属性：エキス分]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CAST([M_DFS商品情報_酒類_調理_価格].[アルコール分] AS VARCHAR) ELSE CAST([UM_K商品マスタ基本属性部].[アルコール度数] AS VARCHAR) END	AS [酒類属性：アルコール度数]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CAST([M_DFS商品情報_酒類_調理_価格].[酸度] AS VARCHAR) ELSE CAST([UM_K商品マスタ基本属性部].[酸度] AS VARCHAR) END	AS [酒類属性：酸度]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CAST([M_DFS商品情報_酒類_調理_価格].[日本酒度] AS VARCHAR) ELSE CAST([UM_K商品マスタ基本属性部].[日本酒度] AS VARCHAR) END	AS [酒類属性：日本酒度]
		/* 基本属性独自項目 */
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_その他].[リターナブルサイン]='1' Then 'リターナブル' Else 'リターナブルでない' End) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[リターナブルサイン]='1' Then 'リターナブル' Else 'リターナブルでない' End) END	AS [容器：容器回収]
		/* 会計属性独自項目 */
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE CAST(CAST([UM_K商品マスタ仕入先別属性部].[新_箱代] AS NUMERIC(9,2)) AS VARCHAR) + '円' END AS [容器：箱代]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE CAST(CAST([UM_K商品マスタ仕入先別属性部].[新_瓶・樽代] AS NUMERIC(9,2)) AS VARCHAR) + '円' END AS [容器：瓶・樽代]
		/* Rev 13.10.31 追加内容 end */
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL
		    THEN (CASE [M_DFS商品情報_基本].[ＰＢ／ＮＢ分類コード]
			         WHEN '1' THEN 'ＮＢ'
					 WHEN '2' THEN '国分オリジナル商品'
					 WHEN '3' THEN '留型'
					 WHEN '4' THEN '手印'
					 WHEN '7' THEN 'ＦＳ'
					 WHEN '8' THEN '物流受託用'
					 WHEN '9' THEN 'PB（企業PB）'
					 ELSE ''
				  END)
		    ELSE (CASE [UM_K商品マスタ基本属性部].[PBサイン]
			         WHEN '1' THEN 'ＮＢ'
					 WHEN '2' THEN '国分オリジナル商品'
					 WHEN '3' THEN '留型'
					 WHEN '4' THEN '手印'
					 WHEN '7' THEN 'ＦＳ'
					 WHEN '8' THEN '物流受託用'
					 WHEN '9' THEN 'PB（企業PB）'
					 ELSE ''
				  END)
		 END AS PBサイン
		,(SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=301 AND コード = [UM_K商品マスタ基本属性部].[予備エリア（１０）]) AS KK消費税課税区分
		,CASE WHEN [UM_K商品マスタ基本属性部].[消費税率] IS NULL 
	          THEN ''
	          ELSE Format(CASE WHEN [UM_K商品マスタ基本属性部].[消費税率開始年月日] <= Replace(@varKijunbi,'/','') THEN [UM_K商品マスタ基本属性部].[消費税率] ELSE [UM_K商品マスタ基本属性部].[旧消費税率] END, '#.#') + '%'
	       END AS 消費税率
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL
			THEN ''
			ELSE ISNULL((SELECT [コード] + ' ' + [名称] FROM [MNT_DFSマスタコードリスト] WITH (NOLOCK) WHERE [システム識別] = 'K' AND [識別CD] = 0 AND [項目番号] = 999 AND [コード] = [UM_K商品マスタ基本属性部].[予備エリア（１）]), '')
			END AS [企業PB分類]
	FROM [WM_DFS検索結果]
		LEFT JOIN [UM_K会計単位マスタ] 
			   ON [UM_K会計単位マスタ].[仕入先CD] = @varShiiresakiCd
			  AND [UM_K会計単位マスタ].[会計単位] = @varKaikeiTani
		LEFT JOIN [UM_K商品マスタ基本属性部]
			   ON [UM_K商品マスタ基本属性部].[仕入先CD] = @varShiiresakiCd
			  AND [UM_K商品マスタ基本属性部].[グループコード] = [UM_K会計単位マスタ].[グループコード]
			  AND [UM_K商品マスタ基本属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [UM_K商品マスタ営業用属性部]
			   ON [UM_K商品マスタ営業用属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			  AND [UM_K商品マスタ営業用属性部].[仕入先CD] = @varShiiresakiCd
		LEFT JOIN [UM_K商品マスタ会計単位別属性部]
			   ON [UM_K商品マスタ会計単位別属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			  AND [UM_K商品マスタ会計単位別属性部].[会計単位] = @varKaikeiTani
			  AND [UM_K商品マスタ会計単位別属性部].[仕入先CD] = @varShiiresakiCd
		LEFT JOIN [UM_K商品マスタ仕入先別属性部]
			   ON [UM_K商品マスタ仕入先別属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			  AND [UM_K商品マスタ仕入先別属性部].[会計単位] = @varKaikeiTani
			  AND [UM_K商品マスタ仕入先別属性部].[仕入先CD] = @varShiiresakiCd
		LEFT JOIN [UM_K統計マスタ]
			   ON [UM_K統計マスタ].[統計コード] = [UM_K商品マスタ基本属性部].[統計コード]
			  AND [UM_K統計マスタ].[仕入先CD] = @varShiiresakiCd
		LEFT JOIN [UM_Kメーカーマスタ]
			   ON [UM_Kメーカーマスタ].[メーカーコード] = [UM_K商品マスタ基本属性部].[メーカーコード]
			  AND [UM_Kメーカーマスタ].[仕入先CD] = @varShiiresakiCd
		LEFT JOIN [UM_K仕入先マスタ] AS 新仕入先
			   ON 新仕入先.[仕入先コード] = [UM_K商品マスタ仕入先別属性部].[新_仕入先コード]
			  AND 新仕入先.[会計単位] = @varKaikeiTani
			  AND 新仕入先.[仕入先CD] = @varShiiresakiCd
		LEFT JOIN [UM_K仕入先マスタ] AS 旧仕入先
			   ON 旧仕入先.[仕入先コード] = [UM_K商品マスタ仕入先別属性部].[旧_仕入先コード]
			  AND 旧仕入先.[会計単位] = @varKaikeiTani
			  AND 旧仕入先.[仕入先CD] = @varShiiresakiCd
		LEFT JOIN [WUM_K商品SPスペックリスト]
			   ON [WUM_K商品SPスペックリスト].[SESSIONID] = [WM_DFS検索結果].[SESSIONID]
			  AND [WUM_K商品SPスペックリスト].[作成日時] = [WM_DFS検索結果].[作成日時]
			  AND [WUM_K商品SPスペックリスト].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [UM_K仕入割戻マスタ]
			   ON [UM_K仕入割戻マスタ].[会計単位] = @varKaikeiTani
			  AND [UM_K仕入割戻マスタ].[商品コード] = [UM_K商品マスタ基本属性部].[国分商品コード]
		LEFT JOIN [M_DFS商品情報_基本]
			   ON [M_DFS商品情報_基本].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_酒類_調理_価格]
			   ON [M_DFS商品情報_酒類_調理_価格].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_品質_栄養成分]
			   ON [M_DFS商品情報_品質_栄養成分].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ]
			   ON [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_品質_詳細1]
			   ON [M_DFS商品情報_品質_詳細1].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_品質_表示2]
			   ON [M_DFS商品情報_品質_表示2].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_品質一般]
			   ON [M_DFS商品情報_品質一般].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_その他]
			   ON [M_DFS商品情報_その他].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_ITF]
			   ON [M_DFS商品情報_ITF].[JIコード] = [WM_DFS検索結果].[JIコード]
		/* Rev 13.10.31 変更内容 sta */
		LEFT JOIN [MNT_DFS画像PATH] ON
			[MNT_DFS画像PATH].[仕入先CD] = @varShiiresakiCd
			AND [WM_DFS検索結果].[JIコード] = [MNT_DFS画像PATH].[JIコード]
		/* Rev 13.10.31 変更内容 end */
		LEFT JOIN [MNT_DFS原産国] AS J_原産国
			   ON [J_原産国].[原産国コード] = [M_DFS商品情報_基本].[原産国コード]
		LEFT JOIN [MNT_DFS原産国] AS K_原産国
			   ON [K_原産国].[原産国コード] = [UM_K商品マスタ基本属性部].[原産国コード]
		LEFT JOIN [MNT_DFS都道府県] AS J_都道府県
			   ON [J_都道府県].[都道府県コード] = [M_DFS商品情報_酒類_調理_価格].[都道府県コード]
		LEFT JOIN [MNT_DFS都道府県] AS K_都道府県
			   ON [K_都道府県].[都道府県コード] = [UM_K商品マスタ基本属性部].[生産都道府県コード]
		LEFT JOIN [MNT_DFS商品カテゴリ] AS J_大カテゴリ
			   ON J_大カテゴリ.[レコード種別] = 1
			  AND J_大カテゴリ.[カテゴリコード_大] = [M_DFS商品情報_基本].[カテゴリーコード_大]
			  AND J_大カテゴリ.[カテゴリコード_中] = ''
			  AND J_大カテゴリ.[カテゴリコード_小] = ''
		LEFT JOIN [MNT_DFS商品カテゴリ] AS J_中カテゴリ
			   ON J_中カテゴリ.[レコード種別] = 2
			  AND J_中カテゴリ.[カテゴリコード_大] = [M_DFS商品情報_基本].[カテゴリーコード_大]
			  AND J_中カテゴリ.[カテゴリコード_中] = [M_DFS商品情報_基本].[カテゴリーコード_中]
			  AND J_中カテゴリ.[カテゴリコード_小] = ''
		LEFT JOIN [MNT_DFS商品カテゴリ] AS J_小カテゴリ
			   ON J_小カテゴリ.[レコード種別] = 3
			  AND J_小カテゴリ.[カテゴリコード_大] = [M_DFS商品情報_基本].[カテゴリーコード_大]
			  AND J_小カテゴリ.[カテゴリコード_中] = [M_DFS商品情報_基本].[カテゴリーコード_中]
			  AND J_小カテゴリ.[カテゴリコード_小] = [M_DFS商品情報_基本].[カテゴリーコード_小]
		LEFT JOIN [MNT_DFS商品カテゴリ] AS K_大カテゴリ
			   ON K_大カテゴリ.[レコード種別] = 1
			  AND K_大カテゴリ.[カテゴリコード_大] = [UM_K商品マスタ基本属性部].[カテゴリーコード大]
			  AND K_大カテゴリ.[カテゴリコード_中] = ''
			  AND K_大カテゴリ.[カテゴリコード_小] = ''
		LEFT JOIN [MNT_DFS商品カテゴリ] AS K_中カテゴリ
			   ON K_中カテゴリ.[レコード種別] = 2
			  AND K_中カテゴリ.[カテゴリコード_大] = [UM_K商品マスタ基本属性部].[カテゴリーコード大]
			  AND K_中カテゴリ.[カテゴリコード_中] = [UM_K商品マスタ基本属性部].[カテゴリーコード中]
			  AND K_中カテゴリ.[カテゴリコード_小] = ''
		LEFT JOIN [MNT_DFS商品カテゴリ] AS K_小カテゴリ
			   ON K_小カテゴリ.[レコード種別] = 3
			  AND K_小カテゴリ.[カテゴリコード_大] = [UM_K商品マスタ基本属性部].[カテゴリーコード大]
			  AND K_小カテゴリ.[カテゴリコード_中] = [UM_K商品マスタ基本属性部].[カテゴリーコード中]
			  AND K_小カテゴリ.[カテゴリコード_小] = [UM_K商品マスタ基本属性部].[カテゴリーコード小]

	LEFT JOIN MNT_DFSマスタコードリスト AS 酒類JII分類 ON
		(酒類JII分類.システム識別 = 'F'
		AND 酒類JII分類.識別CD = 0
		AND 酒類JII分類.項目番号 = 111
		AND 酒類JII分類.コード = M_DFS商品情報_酒類_調理_価格.酒類分類)
		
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

			  
	WHERE
		[WM_DFS検索結果].[SESSIONID] = @varSessionID AND
		[WM_DFS検索結果].[作成日時] = @varCreateDate AND
		[WM_DFS検索結果].[JIコード] <> '' AND
		[WM_DFS検索結果].[JIコード] = (CASE WHEN (@varJICode IS NULL OR @varJICode = '') THEN [WM_DFS検索結果].[JIコード] ELSE @varJICode END) AND
		[WM_DFS検索結果].[出力順] <> (CASE WHEN (@varJICode IS NULL OR @varJICode = '') THEN 0 ELSE ([WM_DFS検索結果].[出力順] + 1) END)
	ORDER BY
		[WM_DFS検索結果].[出力順]
	

/* エラー時処理 */
Error_Exit:

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
