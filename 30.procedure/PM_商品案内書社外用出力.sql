if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_商品案内書社外用出力]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_商品案内書社外用出力]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PM_商品案内書社外用出力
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
 *	関数名		: dbo.PM_商品案内書社外用出力
 *	機能概要	: 商品案内書・社外用の出力で使用するプロシージャ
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
 *				: Rev 17.10.5   No.17_050  「ケース重量基準」追加・ｵｰﾌﾟﾝ価格表示対応 by 松尾
 *				: Rev 17.11.21 No.17_065 「 荷合せ」項目の追加・「アレルゲン」等の項目を削除 by 矢俣
 *  			: Rev 19.01.31 No.18_050 国分様商品情報検索機能改修(s-892) by 松尾み
 *              : Rev 20.8.21  No.148 商品情報検索機能の税率項目追加とデータ連携仕様改修（s-1064） グループコード対応 by 鈴木
 ************************************************************************/

	SELECT
		 [WM_DFS検索結果].[JIコード] AS JIコード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード] END AS [JANコード]
		/* Rev 13.10.31 変更内容 sta */
		,[MNT_DFS画像PATH].[画像保存path]	AS [外観画像]
		/* Rev 13.10.31 変更内容 end */
		,LEFT(CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品名_長] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] END, 8) AS [シート名]
		,LEFT(@varKijunbi, 4) + '/' + SUBSTRING(@varKijunbi, 5, 2) + '/' + SUBSTRING(@varKijunbi, 7, 2) AS [基準日]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CASE WHEN ([M_DFS商品情報_基本].[メーカー終売日] = '' OR [M_DFS商品情報_基本].[メーカー終売日] > @varKijunbi) THEN '' ELSE '終売' END
			ELSE CASE WHEN ([UM_K商品マスタ基本属性部].[終売年月日] = '' OR [UM_K商品マスタ基本属性部].[終売年月日] > @varKijunbi) THEN '' ELSE '終売' END
		 END AS [終売]
		,[UM_K商品マスタ基本属性部].[国分商品コード] AS [KK商品コード]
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
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN '' 
			ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi) 
					THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=4 AND 項目番号=30 AND コード = [UM_K商品マスタ仕入先別属性部].[新_商品税区分])
					ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=4 AND 項目番号=56 AND コード = [UM_K商品マスタ仕入先別属性部].[旧_商品税区分])
				END
		END AS [消費税区分]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN '' 
			ELSE CASE WHEN NOT [UM_K商品マスタ基本属性部].[JIコード] IS NULL
					THEN CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日], '') <= @varKijunbi) AND ISNULL([UM_K商品マスタ仕入先別属性部].[新_バラ小売単価], 0) <> 0
						THEN dbo.fn_FormatMoney([UM_K商品マスタ仕入先別属性部].[新_バラ小売単価])
						ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日], '') > @varKijunbi) AND ISNULL([UM_K商品マスタ仕入先別属性部].[旧_バラ小売単価], 0) <> 0
							THEN dbo.fn_FormatMoney([UM_K商品マスタ仕入先別属性部].[旧_バラ小売単価])
							ELSE CASE WHEN (ISNULL([UM_K商品マスタ基本属性部].[新メーカー希望小売価格適用開始日], '') <= @varKijunbi)
								THEN CASE WHEN [UM_K商品マスタ基本属性部].[新オープン価格フラグ] = '1'
									THEN 'ｵｰﾌﾟﾝ価格' ELSE dbo.fn_FormatMoney([UM_K商品マスタ基本属性部].[新メーカー希望小売バラ価格])
								END
								ELSE CASE WHEN [UM_K商品マスタ基本属性部].[旧オープン価格フラグ] = '1'
									THEN 'ｵｰﾌﾟﾝ価格' ELSE dbo.fn_FormatMoney([UM_K商品マスタ基本属性部].[旧メーカー希望小売バラ価格])
								END
							END
						END
					END
					ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[JIコード] IS NULL
						THEN ''
						ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[オープン価格サイン] = '1'
							THEN 'ｵｰﾌﾟﾝ価格'
							ELSE CASE WHEN (ISNULL([M_DFS商品情報_酒類_調理_価格].[新価格適用日], '') <= @varKijunbi)
								THEN dbo.fn_FormatMoney([M_DFS商品情報_酒類_調理_価格].[メーカー希望小売価格])
								ELSE dbo.fn_FormatMoney([M_DFS商品情報_酒類_調理_価格].[旧小売価格])
							END
						END
					END
				END
		END AS [希望小売]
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
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (CASE WHEN [M_DFS商品情報_基本].[原産国コード] IS NULL THEN [M_DFS商品情報_基本].[原産国] ELSE J_原産国.[原産国] END) + ' ' + ISNULL(J_都道府県.[都道府県],'')
			ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[原産国コード] IS NULL THEN [UM_K商品マスタ基本属性部].[原産国] ELSE K_原産国.[原産国] END) + ' ' + ISNULL(K_都道府県.[都道府県], '')
		 END AS [原産国_県]
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=377 AND コード = [M_DFS商品情報_品質一般].[米トレーサビリティ対象区分]) AS [米トレーサビリティ対象区分]
		,REPLACE([M_DFS商品情報_品質一般].[伝達義務対象原材料名],'$','、') AS [伝達義務対象原材料名]
		,REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE([M_DFS商品情報_品質一般].[産地情報伝達方法],'$','、'),'0','商品パッケージ '),'1','Ｗｅｂサイト '),'2','お客さま相談室 '),'3','出荷伝票 '),'4','規格書・仕様書 '),'9','その他 ') AS [産地情報伝達方法]
		,REPLACE([M_DFS商品情報_品質一般].[米原料産地情報],'$','、') AS [米原料産地情報]
		,[UM_Kメーカーマスタ].[メーカーコード] + NCHAR(10) + [UM_Kメーカーマスタ].[メーカー漢字名称] + NCHAR(10)
		 + (CASE WHEN LEN([UM_Kメーカーマスタ].[郵便番号]) > 3 THEN LEFT([UM_Kメーカーマスタ].[郵便番号], 3) + '-' + SUBSTRING([UM_Kメーカーマスタ].[郵便番号], 4, LEN([UM_Kメーカーマスタ].[郵便番号])-3) ELSE [UM_Kメーカーマスタ].[郵便番号] END) + NCHAR(10) + [UM_Kメーカーマスタ].[メーカー住所漢字] + NCHAR(10)
		 + 'TEL:' + [UM_Kメーカーマスタ].[電話番号] AS [メーカー情報]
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
			THEN CASE WHEN LEN([M_DFS商品情報_基本].[メーカー終売日])=8 THEN SUBSTRING([M_DFS商品情報_基本].[メーカー終売日],1,4) + '/' + SUBSTRING([M_DFS商品情報_基本].[メーカー終売日],5,2) + '/' + SUBSTRING([M_DFS商品情報_基本].[メーカー終売日],7,2) ELSE '' END
			ELSE CASE WHEN LEN([UM_K商品マスタ基本属性部].[終売年月日])=8 THEN SUBSTRING([UM_K商品マスタ基本属性部].[終売年月日],1,4) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[終売年月日],5,2) + '/' + SUBSTRING([UM_K商品マスタ基本属性部].[終売年月日],7,2) ELSE '' END
		 END AS [終売年月日]
		/* Rev 13.10.31 追加内容 start */
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ITFコード] ELSE [UM_K商品マスタ基本属性部].[ITFコード] END	AS [GTINコード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_基本].[メーカー発売日]<>'' THEN SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],1,4) + '年' + SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],5,2) + '月' + SUBSTRING([M_DFS商品情報_基本].[メーカー発売日],7,2) + '日' Else '' End) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[発売年月日]<>'' Then + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],1,4) + '年' + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],5,2) + '月' + SUBSTRING([UM_K商品マスタ基本属性部].[発売年月日],7,2) + '日' Else '' End) END	AS [発売日]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[販売エリア] ELSE [UM_K商品マスタ営業用属性部].[発売地区] END	AS [発売地区]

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
		/* Rev 13.10.31 追加内容 end */
		,(SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=301 AND コード = [UM_K商品マスタ基本属性部].[予備エリア（１０）]) AS KK消費税課税区分
		,CASE WHEN [UM_K商品マスタ基本属性部].[消費税率] IS NULL 
	          THEN ''
	          ELSE Format(CASE WHEN [UM_K商品マスタ基本属性部].[消費税率開始年月日] <= Replace(@varKijunbi,'/','') THEN [UM_K商品マスタ基本属性部].[消費税率] ELSE [UM_K商品マスタ基本属性部].[旧消費税率] END, '#.#') + '%'
	       END AS 消費税率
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
		LEFT JOIN [UM_K商品マスタ仕入先別属性部]
			   ON [UM_K商品マスタ仕入先別属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
			  AND [UM_K商品マスタ仕入先別属性部].[会計単位] = @varKaikeiTani
			  AND [UM_K商品マスタ仕入先別属性部].[仕入先CD] = @varShiiresakiCd
		LEFT JOIN [UM_Kメーカーマスタ]
			   ON [UM_Kメーカーマスタ].[メーカーコード] = [UM_K商品マスタ基本属性部].[メーカーコード]
			  AND [UM_Kメーカーマスタ].[仕入先CD] = @varShiiresakiCd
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
		/* Rev 13.10.31 変更内容 end */		LEFT JOIN [MNT_DFS原産国] AS J_原産国
			   ON [J_原産国].[原産国コード] = [M_DFS商品情報_基本].[原産国コード]
		LEFT JOIN [MNT_DFS原産国] AS K_原産国
			   ON [K_原産国].[原産国コード] = [UM_K商品マスタ基本属性部].[原産国コード]
		LEFT JOIN [MNT_DFS都道府県] AS J_都道府県
			   ON [J_都道府県].[都道府県コード] = [M_DFS商品情報_酒類_調理_価格].[都道府県コード]
		LEFT JOIN [MNT_DFS都道府県] AS K_都道府県
			   ON [K_都道府県].[都道府県コード] = [UM_K商品マスタ基本属性部].[生産都道府県コード]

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

	LEFT JOIN [UM_K商品マスタ会計単位別属性部] ON
	    ([UM_K商品マスタ会計単位別属性部].[仕入先CD] = @varShiiresakiCd
		AND [UM_K商品マスタ会計単位別属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
		AND [UM_K商品マスタ会計単位別属性部].[会計単位] = @varKaikeiTani)

	WHERE
		[SESSIONID] = @varSessionID AND
		[作成日時] = @varCreateDate AND
		[WM_DFS検索結果].[JIコード] <> '' AND
		[WM_DFS検索結果].[JIコード] = (CASE WHEN (@varJICode IS NULL OR @varJICode = '') THEN [WM_DFS検索結果].[JIコード] ELSE @varJICode END) AND
		[WM_DFS検索結果].[出力順] <> (CASE WHEN (@varJICode IS NULL OR @varJICode = '') THEN 0 ELSE ([WM_DFS検索結果].[出力順] + 1) END)
	ORDER BY
		[WM_DFS検索結果].[出力順]


END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
