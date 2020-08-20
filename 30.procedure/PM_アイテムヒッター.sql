if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_アイテムヒッター]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_アイテムヒッター]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PM_アイテムヒッター
	 @varSessionID varchar(20)			/* ｾｯｼｮﾝID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
	,@varKijunbi varchar(8)				/* 基準日 */
	,@varKaikeiTani varchar(2)			/* 会計単位 */
	,@varJICode varchar(8)				/* JIコード */
AS
BEGIN

/************************************************************************
 *  オブジェクト  : ストアドプロシージャ
 *  関数名        : dbo.PM_アイテムヒッター
 *  機能概要      : アイテムヒッターのダウンロード用プロシージャ
 *  引数          : varSessionID      : セッションID
 *                : varCreateDate     : 作成日時
 *                : varShiiresakiCd   : 仕入先CD
 *                : varKijunbi        : 基準日
 *                : varKaikeiTani     : 会計単位
 *                : varJICode         : JIコード
 *  戻値          : 成否
 *  備考          : 
 *  更新履歴      : Rev 13.10.9 新規作成 by tamura
 *                : Rev 14.3.18 ブランド名、商品名の順序を変更 by 鈴木
 *                : Rev 16.8.1  No.16_037 国分商品検索画面改修 項目名修正 by 末永
 *                : Rev 17.2.28  国分商品情報無し時に「品質管理表示方法」が誤っている不具合修正 by 鈴木
 *                : Rev 17.10.5  No.17_050　品質管理表示期間の単位修正・ｵｰﾌﾟﾝ価格表示対応 by 松尾
 *                : Rev 18.3.1   No.17_083 商品情報システム 画像連携改修（s-815） by 鈴木
 *  			  : Rev 19.01.31 No.18_050 国分様商品情報検索機能改修(s-892) by 松尾み
 *                : Rev 20.8.19  No.148 商品情報検索機能の税率項目追加とデータ連携仕様改修（s-1064） グループコード対応、消費税項目追加 by 鈴木
 ************************************************************************/
DECLARE @return_value		int
DECLARE @varKaikeiTaniNm	varchar(40)
DECLARE @varGroupCd			varchar(3)
	
	-- PWUM_K商品SPスペックリスト作成 呼び出し
	EXEC @return_value = [dbo].[PWUM_K商品SPスペックリスト作成] @varSessionID, @varCreateDate, @varShiiresakiCd
	
	IF @return_value <> 0 GOTO Error_Exit
	IF @@error <> 0 GOTO Error_Exit
	
	SELECT @varKaikeiTaniNm = [会計単位名]
	     , @varGroupCd = [グループコード]
	  FROM [UM_K会計単位マスタ]
	 WHERE [仕入先CD]= @varShiiresakiCd
	   AND [会計単位] = @varKaikeiTani
	
	IF @return_value <> 0 GOTO Error_Exit
	IF @@error <> 0 GOTO Error_Exit

	SELECT
		'' AS 品番
		,'' AS 品名
		,'' AS 価格
		,'' AS 価格単位
		,'' AS コメント
		,[WM_DFS検索結果].[JIコード] AS ＪＦコード
		,'' AS Ａ社商品コード
		,[UM_K商品マスタ基本属性部].[国分商品コード] AS Ｋ社商品コード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [ブランド名_カナ] + ' ' + [M_DFS商品情報_基本].[メーカー正式商品名_カナ] ELSE [UM_K商品マスタ基本属性部].[正式商品名カナ] END AS 正式商品名カナ
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[規格_カナ] ELSE UM_K商品マスタ基本属性部.[規格カナ] END AS 規格カナ
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品カナ名_長] ELSE [UM_K商品マスタ基本属性部].[略式商品名カナ] END AS 略式商品名カナ
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [ブランド名_漢字] + ' ' + [M_DFS商品情報_基本].[商品名_長] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] END AS [商品名漢字（１）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[規格_漢字] ELSE [UM_K商品マスタ基本属性部].[規格漢字] END AS 規格漢字
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_単品入数] ELSE [UM_K商品マスタ基本属性部].[入数] END AS 入数
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CAST([M_DFS商品情報_ITF].[パック_中装_単品入数] AS VARCHAR) ELSE CAST([UM_K商品マスタ基本属性部].[ボール内入数] AS VARCHAR) END AS ボール内入数
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CAST([M_DFS商品情報_ITF].[ボール数] AS VARCHAR) ELSE CAST([UM_K商品マスタ基本属性部].[ボール数] AS VARCHAR) END AS ボール数
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN CAST([M_DFS商品情報_ITF].[荷合せ数] AS VARCHAR) ELSE CAST([UM_K商品マスタ基本属性部].[荷合せ数] AS VARCHAR) END AS 荷合せ数
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード] END AS ＪＡＮコード
        ,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ITFコード] ELSE [UM_K商品マスタ基本属性部].[ITFコード] END AS ＩＴＦコード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ＳＤＰコード] ELSE [UM_K商品マスタ基本属性部].[ＳＤＰ商品コード] END AS ＳＤＰ商品コード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカープライベートコード] ELSE [UM_K商品マスタ基本属性部].[メーカー商品コード] END AS メーカー商品コード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[カテゴリーコード_大] ELSE [UM_K商品マスタ基本属性部].[カテゴリーコード大] END AS [カテゴリーコード（大）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN J_大カテゴリ.[分類名称] ELSE K_大カテゴリ.[分類名称] END AS [カテゴリー（大）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[カテゴリーコード_中] ELSE [UM_K商品マスタ基本属性部].[カテゴリーコード中] END AS [カテゴリーコード（中）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN J_大カテゴリ.[分類名称] ELSE K_中カテゴリ.[分類名称] END AS [カテゴリー（中）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[カテゴリーコード_小] ELSE [UM_K商品マスタ基本属性部].[カテゴリーコード小] END AS [カテゴリーコード（小）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN J_大カテゴリ.[分類名称] ELSE K_小カテゴリ.[分類名称] END AS [カテゴリー（小）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカー発売日] ELSE [UM_K商品マスタ基本属性部].[発売年月日] END AS 発売年月日
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカー終売日] ELSE [UM_K商品マスタ基本属性部].[終売年月日] END AS 終売年月日
		, CASE WHEN (ISNULL([UM_K商品マスタ基本属性部].[新メーカー希望小売価格適用開始日],'') <= @varKijunbi) 
			THEN CAST([UM_K商品マスタ基本属性部].[新メーカー希望小売バラ価格] AS NUMERIC(9,0))
			ELSE CAST([UM_K商品マスタ基本属性部].[旧メーカー希望小売バラ価格] AS NUMERIC(9,0))
			END AS 希望小売価格
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_重量] ELSE [UM_K商品マスタ基本属性部].[ケース重量] END ケース重量
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[内容量] ELSE [UM_K商品マスタ基本属性部].[総内容量] END AS 総内容量
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[内容量単位コード] ELSE [UM_K商品マスタ基本属性部].[総内容量単位コード] END AS 総内容量単位コード
		,UPPER(CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=25 AND コード = [M_DFS商品情報_基本].[内容量単位コード]) ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=25 AND コード = [UM_K商品マスタ基本属性部].[総内容量単位コード]) END) AS 総内容量単位
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[総重量] ELSE [UM_K商品マスタ基本属性部].[バラ重量] END バラ重量
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_重量] ELSE [UM_K商品マスタ基本属性部].[ボール重量] END ボール重量
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN[M_DFS商品情報_基本].[内容物容器形態コード] ELSE [UM_K商品マスタ基本属性部].[内容物容器形態コード] END AS 内容物容器形態コード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=26 AND コード = [M_DFS商品情報_基本].[内容物容器形態コード])
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=26 AND コード = [UM_K商品マスタ基本属性部].[内容物容器形態コード])
		 END AS 内容物容器形態
		,[UM_K商品マスタ基本属性部].[国分容器コード] AS 独自容器コード
		,CASE WHEN [UM_K商品マスタ基本属性部].[国分容器コード] IS NULL 
			THEN ''
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=201 AND コード = [UM_K商品マスタ基本属性部].[国分容器コード])
		 END AS 独自容器
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_その他].[リターナブルサイン] 
			ELSE [UM_K商品マスタ基本属性部].[リターナブルサイン]
		 END AS リターナブルサイン
		 ,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN (CASE WHEN [M_DFS商品情報_その他].[リターナブルサイン]='1' Then 'リターナブル' Else 'リターナブルでない' End) ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[リターナブルサイン]='1' Then 'リターナブル' Else 'リターナブルでない' End) END	AS 容器回収
		 ,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[業務用区分] ELSE [UM_K商品マスタ基本属性部].[業務・家庭用区分] END AS [業務／家庭用区分コード]
		 ,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CASE [M_DFS商品情報_基本].[業務用区分] WHEN '2' THEN '業務用' WHEN '3' THEN '業務用小売' ELSE '家庭用' END
			ELSE CASE [UM_K商品マスタ基本属性部].[業務・家庭用区分] WHEN '1' THEN '業務用' WHEN '2' THEN '業務用小売' ELSE '家庭用' END
		 END AS [業務／家庭用区分]
		 ,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CAST([M_DFS商品情報_品質_詳細1].[品質保証期間値] AS VARCHAR) + (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=33 AND コード = [M_DFS商品情報_品質_詳細1].[品質保証期間単位コード])
			 ELSE CAST([UM_K商品マスタ基本属性部].[鮮度管理基準期間] AS VARCHAR) + (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=49 AND コード = [UM_K商品マスタ基本属性部].[鮮度管理基準区分]) 
			 END AS 品質管理期間
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_品質_詳細1].[製造年月日・賞味期限表示方法] ELSE [UM_K商品マスタ基本属性部].[製造年月日・賞味期限表示方法] END AS 製造年月日・賞味期限表示方法コード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=51 AND コード = [M_DFS商品情報_品質_詳細1].[製造年月日・賞味期限表示方法])
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=51 AND コード = [UM_K商品マスタ基本属性部].[製造年月日・賞味期限表示方法])
		 END AS 製造年月日・賞味期限表示方法
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_縦] ELSE [UM_K商品マスタ基本属性部].[ケース縦寸法] END ケース縦寸法
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_横] ELSE [UM_K商品マスタ基本属性部].[ケース横寸法] END ケース横寸法
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[ケース高さ寸法] END ケース高さ寸法
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_奥行] ELSE [UM_K商品マスタ基本属性部].[バラ縦寸法] END バラ縦寸法
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_幅] ELSE [UM_K商品マスタ基本属性部].[バラ横寸法] END バラ横寸法
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[バラ高さ寸法] END バラ高さ寸法
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_縦] ELSE [UM_K商品マスタ基本属性部].[ボール縦寸法] END ボール縦寸法
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_横] ELSE [UM_K商品マスタ基本属性部].[ボール横寸法] END ボール横寸法
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[ボール高さ寸法] END ボール高さ寸法
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[配送ロット] ELSE [UM_K商品マスタ基本属性部].[配送ロット] END AS 配送ロット
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN[M_DFS商品情報_酒類_調理_価格].[都道府県コード] ELSE [UM_K商品マスタ基本属性部].[生産都道府県コード] END AS 生産都道府県コード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN ISNULL(J_都道府県.[都道府県],'') ELSE ISNULL(K_都道府県.[都道府県], '') END AS 生産都道府県
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (CASE WHEN [M_DFS商品情報_基本].[原産国コード] IS NULL OR [M_DFS商品情報_基本].[原産国コード] = '' OR [M_DFS商品情報_基本].[原産国コード] = '29' THEN [M_DFS商品情報_基本].[原産国] ELSE J_原産国.[原産国] END)
			ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[原産国コード] IS NULL OR [UM_K商品マスタ基本属性部].[原産国コード] = '' OR [UM_K商品マスタ基本属性部].[原産国コード] = '29' THEN [UM_K商品マスタ基本属性部].[原産国] ELSE K_原産国.[原産国] END)
		 END AS 原産国
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酒類分類コード大] ELSE [UM_K商品マスタ基本属性部].[酒類分類コード大] END AS [酒類分類コード（大）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=101 AND コード = [M_DFS商品情報_酒類_調理_価格].[酒類分類コード大])
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=101 AND コード = [UM_K商品マスタ基本属性部].[酒類分類コード大])
		 END AS [酒類分類（大）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酒類分類コード中] ELSE [UM_K商品マスタ基本属性部].[酒類分類コード中] END AS [酒類分類コード（中）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=102 AND コード = [M_DFS商品情報_酒類_調理_価格].[酒類分類コード中])
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=102 AND コード = [UM_K商品マスタ基本属性部].[酒類分類コード中])
		 END AS [酒類分類（中）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酒類分類コード小] ELSE [UM_K商品マスタ基本属性部].[酒類分類コード小] END AS [酒類分類コード（小）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=103 AND コード = [M_DFS商品情報_酒類_調理_価格].[酒類分類コード小])
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=103 AND コード = [UM_K商品マスタ基本属性部].[酒類分類コード小])
		 END AS [酒類分類（小）]
		,[UM_K商品マスタ基本属性部].[酒類種別コード] AS 酒類種別コード
		,[UM_K商品マスタ基本属性部].[酒類度数コード] AS 酒類度数コード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN ''
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=111 AND コード = UM_K商品マスタ基本属性部.酒類種別コード + UM_K商品マスタ基本属性部.酒類度数コード)
		 END AS 酒類種別
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[アルコール分] ELSE [UM_K商品マスタ基本属性部].[アルコール度数] END AS アルコール度数
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[エキス分] ELSE [UM_K商品マスタ基本属性部].[エキス分] END AS エキス分
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_品質_詳細1].[保存時温度帯区分] ELSE [UM_K商品マスタ基本属性部].[保存方法] END AS 保存方法コード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=28 AND コード = [M_DFS商品情報_品質_詳細1].[保存時温度帯区分]) 
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=28 AND コード = [UM_K商品マスタ基本属性部].[保存方法])
		 END AS 保存方法
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[日本酒度] ELSE [UM_K商品マスタ基本属性部].[日本酒度] END AS 日本酒度
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[酸度] ELSE [UM_K商品マスタ基本属性部].[酸度] END AS 酸度
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[清酒麹米名] ELSE [UM_K商品マスタ基本属性部].[麹米] END AS 麹米
		,[UM_K商品マスタ基本属性部].[麹米精米歩合] AS 麹米精米歩合
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[清酒掛米名] ELSE [UM_K商品マスタ基本属性部].[掛米] END AS 掛米
		,[UM_K商品マスタ基本属性部].[掛米精米歩合] AS 掛米精米歩合
		,[UM_K商品マスタ基本属性部].[メーカーコード] AS メーカーコード
		,[UM_K商品マスタ基本属性部].[統計コード] AS 統計コード
		,[UM_K商品マスタ基本属性部].[リニューアル日] AS Ｋ社リニューアル日
		,[UM_K商品マスタ基本属性部].[ケース重量基準サイン] AS ケース重量基準サインコード
		,CASE WHEN [UM_K商品マスタ基本属性部].[ケース重量基準サイン] IS NULL 
			THEN ''
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=202 AND コード = [UM_K商品マスタ基本属性部].[ケース重量基準サイン])
		 END AS ケース重量基準サイン
		,'' AS 商品区分
		,'' AS 商品細目区分
		,'' AS A社税区分コード
		,'' AS A社税区分
		,'' AS A社箱代
		,'' AS A社瓶・樽代
		,'' AS 参考仕切単価
		,'' AS 参考評価単価
		,[UM_K商品マスタ基本属性部].[メーカーコード] AS K社メーカーコード
		,[UM_Kメーカーマスタ].[メーカー名カナ] AS K社メーカー名カナ
		,[UM_Kメーカーマスタ].[メーカー漢字名称] AS K社メーカー漢字名称
		,[UM_Kメーカーマスタ].[郵便番号] AS K社メーカー郵便番号
		,[UM_Kメーカーマスタ].[メーカー住所漢字] AS K社メーカー住所漢字
		,[UM_Kメーカーマスタ].[電話番号] AS K社メーカー電話番号
		,'' AS A社メーカーコード
		,'' AS A社メーカー名カナ
		,'' AS A社メーカー名称
		,'' AS A社メーカー郵便番号
		,'' AS A社メーカー住所１
		,'' AS A社メーカー住所２
		,'' AS A社メーカー電話番号
		,[UM_K商品マスタ営業用属性部].[商品ポジショニング] AS 商品ポジショニングコード
		,CASE [UM_K商品マスタ営業用属性部].[商品ポジショニング] WHEN 2 THEN '定番推奨アイテム' WHEN 3 THEN '新商品・ＨＯＴアイテム' WHEN 4 THEN 'ＫＫスペシャルアイテム' ELSE '' END AS 商品ポジショニング
		,[UM_K商品マスタ営業用属性部].[発売地区] AS 発売地区
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_品質_表示2].[一括表示：原材料名] ELSE [UM_K商品マスタ営業用属性部].[原材料・添加物] END AS 原材料・添加物
		,[UM_K商品マスタ営業用属性部].[受注締時刻] AS 受注締時刻
		,[UM_K商品マスタ営業用属性部].[到着日数] AS [到着日数（リードタイム）]
		,[UM_K商品マスタ営業用属性部].[メーカー商品コメント] AS [商品コメント（メーカー）]
		,[UM_K商品マスタ営業用属性部].[ＭＤ商品コメント] AS [商品コメント（ＭＤ）]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[ＰＯＰコメント] ELSE [UM_K商品マスタ営業用属性部].[ＰＯＰコメント] END AS [ＰＯＰコメント]
		,LEN(CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[ＰＯＰコメント] ELSE [UM_K商品マスタ営業用属性部].[ＰＯＰコメント] END) AS [ＰＯＰコメント文字数]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[広告宣伝及びそのメディア] ELSE [UM_K商品マスタ営業用属性部].[広告宣伝及びそのメディア] END AS [広告宣伝及びそのメディア]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[導入予定小売業] ELSE [UM_K商品マスタ営業用属性部].[導入予定小売業] END AS 導入予定小売業
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[他社競合品] ELSE [UM_K商品マスタ営業用属性部].[他社競合品] END AS 他社競合品
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_適用開始日] <= @varKijunbi THEN [UM_K商品マスタ仕入先別属性部].[新_仕入先コード] ELSE [UM_K商品マスタ仕入先別属性部].[旧_仕入先コード] END END AS 仕入先コード
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_適用開始日] <= @varKijunbi THEN [UM_K商品マスタ仕入先別属性部].[新_バラ仕入単価] ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ仕入単価] END END AS 仕入単価バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_適用開始日] <= @varKijunbi THEN [UM_K商品マスタ仕入先別属性部].[新_バラ会員店単価] ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ会員店単価] END END AS 会員店単価バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_適用開始日] <= @varKijunbi THEN [UM_K商品マスタ仕入先別属性部].[新_バラ大卸単価] ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ大卸単価] END END AS 大卸単価バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_適用開始日] <= @varKijunbi THEN [UM_K商品マスタ仕入先別属性部].[新_バラ卸単価] ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ卸単価] END END	AS 卸単価バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_適用開始日] <= @varKijunbi THEN [UM_K商品マスタ仕入先別属性部].[新_バラ単価５] ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ単価５] END END	AS [単価（５）バラ]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_適用開始日] <= @varKijunbi THEN [UM_K商品マスタ仕入先別属性部].[新_バラ単価６] ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ単価６] END END	AS [単価（６）バラ]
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
		END AS 小売単価バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_箱代] END AS 箱代
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_瓶・樽代] END AS 瓶・樽代
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_適用開始日] <= @varKijunbi THEN [UM_K商品マスタ仕入先別属性部].[新_商品税区分] ELSE [UM_K商品マスタ仕入先別属性部].[旧_商品税区分] END END AS K社商品税区分コード
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN '' 
			ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_適用開始日] <= @varKijunbi 
					THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=4 AND 項目番号=30 AND コード = [UM_K商品マスタ仕入先別属性部].[新_商品税区分])
					ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=4 AND 項目番号=56 AND コード = [UM_K商品マスタ仕入先別属性部].[旧_商品税区分])
				END
		END AS K社商品税区分
		,ISNULL([SPスペックCD1],'') + ISNULL([SPスペックCD2],'') + ISNULL([SPスペックCD3],'') + ISNULL([SPスペックCD4],'') + ISNULL([SPスペックCD5],'') + ISNULL([SPスペックCD6],'') + ISNULL([SPスペックCD7],'')
		 + ISNULL([SPスペックCD8],'') + ISNULL([SPスペックCD9],'') + ISNULL([SPスペックCD10],'') + ISNULL([SPスペックCD11],'') + ISNULL([SPスペックCD12],'') + ISNULL([SPスペックCD13],'') + ISNULL([SPスペックCD14],'') AS ＳＰスペックコード
		,ISNULL([SPスペック出力用1],'') + ISNULL([SPスペック出力用2],'') + ISNULL([SPスペック出力用3],'') + ISNULL([SPスペック出力用4],'') + ISNULL([SPスペック出力用5],'') + ISNULL([SPスペック出力用6],'') + ISNULL([SPスペック出力用7],'')
		 + ISNULL([SPスペック出力用8],'') + ISNULL([SPスペック出力用9],'') + ISNULL([SPスペック出力用10],'') + ISNULL([SPスペック出力用11],'') + ISNULL([SPスペック出力用12],'') + ISNULL([SPスペック出力用13],'') + ISNULL([SPスペック出力用14],'') AS ＳＰスペック名称
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE [UM_K商品マスタ会計単位別属性部].[ローカル統計コード] END AS ローカル統計コード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_基本].[商品特徴_フル] 
			ELSE (CASE WHEN ISNULL([UM_K商品マスタ営業用属性部].[メーカー商品コメント], '') = '' THEN [UM_K商品マスタ営業用属性部].[ＭＤ商品コメント] ELSE
                    CASE WHEN ISNULL([UM_K商品マスタ営業用属性部].[ＭＤ商品コメント], '') = '' THEN [UM_K商品マスタ営業用属性部].[メーカー商品コメント] ELSE [UM_K商品マスタ営業用属性部].[メーカー商品コメント] + '　' + [UM_K商品マスタ営業用属性部].[ＭＤ商品コメント] END END)
		 END AS [商品コメント（ＫＫ）]
		,'' AS [商品コメント（ＡＣ）]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN '' 
			ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi)
				     THEN CASE WHEN (ISNULL([新仕入先].[新_適用開始日],'') <= @varKijunbi) THEN [新仕入先].[新_社名・屋号漢字] ELSE [新仕入先].[旧_社名・屋号漢字] END
					  ELSE CASE WHEN (ISNULL([旧仕入先].[新_適用開始日],'') <= @varKijunbi) THEN [旧仕入先].[新_社名・屋号漢字] ELSE [旧仕入先].[旧_社名・屋号漢字] END
				 END
		END AS 仕入先名称
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN '' 
			ELSE CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi)
				     THEN CASE WHEN (ISNULL([新仕入先].[新_適用開始日],'') <= @varKijunbi) THEN 新仕入先.[新_口座細分名漢字] ELSE 新仕入先.[旧_口座細分名漢字] END
					  ELSE CASE WHEN (ISNULL([旧仕入先].[新_適用開始日],'') <= @varKijunbi) THEN 旧仕入先.[新_口座細分名漢字] ELSE 旧仕入先.[旧_口座細分名漢字] END
				 END
		END AS 仕入先口座名称
        ,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE CASE WHEN [UM_K商品マスタ仕入先別属性部].[新_適用開始日] <= @varKijunbi THEN [UM_K商品マスタ仕入先別属性部].[新_バラ卸単価] ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ卸単価] END END AS 卸単価
		,CASE WHEN [MNT_DFS画像PATH].[画像保存path] = 'noimage.jpg'
		      THEN ''
              ELSE 'https://www.f-aspit.com/aspit/safetyfood/sf/files/' + Replace([MNT_DFS画像PATH].[画像保存path], '\', '/')
		  END AS ファイル名1
		,'' AS タイトル名1
		,'' AS コメント名1
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=377 AND コード = [M_DFS商品情報_品質一般].[米トレーサビリティ対象区分]) AS 米トレーサビリティ対象区分
		,REPLACE([M_DFS商品情報_品質一般].[伝達義務対象原材料名],'$','、') AS 伝達義務対象原材料名
		,REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE([M_DFS商品情報_品質一般].[産地情報伝達方法],'$','、'),'0','商品パッケージ '),'1','Ｗｅｂサイト '),'2','お客さま相談室 '),'3','出荷伝票 '),'4','規格書・仕様書 '),'9','その他 ') AS 産地情報伝達方法
		,REPLACE([M_DFS商品情報_品質一般].[米原料産地情報],'$','、') AS 米原料産地情報
		
	FROM [WM_DFS検索結果]
		LEFT JOIN [UM_K商品マスタ基本属性部]
			   ON [UM_K商品マスタ基本属性部].[仕入先CD] = @varShiiresakiCd
			  AND [UM_K商品マスタ基本属性部].[グループコード] = @varGroupCd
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
			   ON [UM_K統計マスタ].[仕入先CD]       = [UM_K商品マスタ基本属性部].[仕入先CD]
			  AND [UM_K統計マスタ].[グループコード] = [UM_K商品マスタ基本属性部].[グループコード]
			  AND [UM_K統計マスタ].[統計コード]     = [UM_K商品マスタ基本属性部].[統計コード]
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
		LEFT JOIN [M_DFS商品情報_品質_詳細2]
			   ON [M_DFS商品情報_品質_詳細2].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_品質_表示1]
			   ON [M_DFS商品情報_品質_表示1].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_品質_表示2]
			   ON [M_DFS商品情報_品質_表示2].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_品質一般]
			   ON [M_DFS商品情報_品質一般].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_その他]
			   ON [M_DFS商品情報_その他].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_ITF]
			   ON [M_DFS商品情報_ITF].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [M_DFS商品情報_画像]
			   ON [M_DFS商品情報_画像].[共通商品コード] = (CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード] END)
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
		LEFT JOIN [MNT_DFS画像PATH]
			   ON [MNT_DFS画像PATH].[仕入先CD] = @varShiiresakiCd
			  AND [MNT_DFS画像PATH].[JIコード] = [WM_DFS検索結果].[JIコード]
	WHERE
		[WM_DFS検索結果].[SESSIONID] = @varSessionID AND
		[WM_DFS検索結果].[作成日時] = @varCreateDate AND
		[WM_DFS検索結果].[JIコード] <> '' AND
		[WM_DFS検索結果].[JIコード] = (CASE WHEN (@varJICode IS NULL OR @varJICode = '') THEN [WM_DFS検索結果].[JIコード] ELSE @varJICode END) AND
		[WM_DFS検索結果].[出力順] <> 0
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
