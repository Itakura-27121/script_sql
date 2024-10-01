if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_商品データダウンロード]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_商品データダウンロード]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
SET NOCOUNT ON
GO

CREATE PROCEDURE PM_商品データダウンロード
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
 *  関数名        : dbo.PM_商品データダウンロード
 *  機能概要      : 商品データ照会のダウンロード用プロシージャ
 *  引数          : varSessionID     : セッションID
 *                : varCreateDate    : 作成日時
 *                : varShiiresakiCd  : 仕入先CD
 *                : varKijunbi       : 基準日
 *                : varKaikeiTani    : 会計単位
 *                : varJICode        : JIコード
 *  戻値          : 成否
 *  備考          : 
 *  更新履歴      : Rev 11.11.2 新規作成 by 吉村
 *                : Rev 12.12.14 見積情報用項目追加 by 鈴木
 *                : Rev 13.09.20 JIコード追加 by 成尾
 *                : Rev 13.12.25 「製造年月日_賞味期限表示方法」部 バグ修正 by tamura
 *                : Rev 14.3.18 ブランド名、商品名の順序を変更 by 鈴木
 *                : Rev 16.8.25 不具合対応 by 鈴木
 *                : Rev 16.11.16 No.16_037 国分商品検索画面改修 by 藤本
 *				  : Rev 17.10.5  No.17_050 ｵｰﾌﾟﾝ価格表示対応 by 松尾
 *				  : Rev 18.1.10  No.17_065 項目追加 by 鈴木
 *                : Rev 18.3.1   No.17_083 商品情報システム 画像連携改修（s-815） by 鈴木
 *     			  : Rev 19.01.31 No.18_050 国分様商品情報検索機能改修(s-892) by 松尾み
 *                : Rev 20.8.19  No.148 商品情報検索機能の税率項目追加とデータ連携仕様改修（s-1064） グループコード対応、消費税項目追加 by 鈴木
 *                : Rev 21.11.11 【保守対応】「ネット通販サイン」ラベル変更のお願い by 鈴木
 *                : Rev 21.12.13 No.210 商品情報検索機能のPBサイン仕様改修（s-1088）
 *                :              No.275 商品情報検索 要注意仕入先仕様の改修（s-1127）by 鈴木
 *                : V2A9-1079 商品情報検索システム PB商品項目の定義変更対応（s-1351）by 村山
 ************************************************************************/
DECLARE @return_value		int
DECLARE @varKaikeiTaniNm	varchar(40)
DECLARE @varGroupCd			varchar(3)
DECLARE @varYobiArea		varchar(1)
	
	-- PWUM_K商品SPスペックリスト作成 呼び出し
	EXEC @return_value = [dbo].[PWUM_K商品SPスペックリスト作成] @varSessionID, @varCreateDate, @varShiiresakiCd
	
	IF @return_value <> 0 GOTO Error_Exit
	IF @@error <> 0 GOTO Error_Exit
	
	SELECT @varKaikeiTaniNm = [会計単位名]
	     , @varGroupCd = [グループコード]
	     , @varYobiArea = [予備エリア１]
	  FROM [UM_K会計単位マスタ] WITH(NOLOCK)
	 WHERE [仕入先CD]= @varShiiresakiCd
	   AND [会計単位] = @varKaikeiTani
	
	IF @return_value <> 0 GOTO Error_Exit
	IF @@error <> 0 GOTO Error_Exit

	SELECT
		 [WM_DFS検索結果].[JIコード] AS JIコード
		,[UM_K商品マスタ基本属性部].[国分商品コード] AS KK商品コード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CASE WHEN ([M_DFS商品情報_基本].[メーカー終売日] = '' OR [M_DFS商品情報_基本].[メーカー終売日] > @varKijunbi) THEN '' ELSE '終売' END
			ELSE CASE WHEN ([UM_K商品マスタ基本属性部].[終売年月日] = '' OR [UM_K商品マスタ基本属性部].[終売年月日] > @varKijunbi) THEN '' ELSE '終売' END
		 END AS 終売
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[共通商品コード] ELSE [UM_K商品マスタ基本属性部].[JANコード] END AS JANコード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[パック共通商品コード] ELSE [UM_K商品マスタ基本属性部].[パックＪＡＮコード] END AS パックJANコード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[ケース共通商品コード] ELSE [UM_K商品マスタ基本属性部].[ケースＪＡＮコード] END AS ケースJANコード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ITFコード] ELSE [UM_K商品マスタ基本属性部].[ITFコード] END AS ITFコード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[SDPコード] ELSE [UM_K商品マスタ基本属性部].[SDP商品コード] END AS SDPコード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカープライベートコード] ELSE [UM_K商品マスタ基本属性部].[メーカー商品コード] END AS メーカー商品コード
		,CASE WHEN IsNull(UM_K要注意仕入先商品.予備ﾌﾗｸﾞ1, '') <> '' THEN '要注意' ELSE '' END AS 要注意仕入先商品
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [ブランド名_漢字] + ' ' + [M_DFS商品情報_基本].[商品名_長] + ' ' + [規格_漢字] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] + ' ' + [規格漢字] END AS 商品名規格
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [ブランド名_漢字] + ' ' + [M_DFS商品情報_基本].[商品名_長] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] END AS 商品名
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [規格_漢字] ELSE [規格漢字] END AS 規格
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [ブランド名_カナ] + ' ' + [M_DFS商品情報_基本].[メーカー正式商品名_カナ] + ' ' + [規格_カナ] ELSE [UM_K商品マスタ基本属性部].[正式商品名カナ] + ' ' + [規格カナ] END AS 商品名規格カナ
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [ブランド名_カナ] + ' ' + [M_DFS商品情報_基本].[メーカー正式商品名_カナ]                     ELSE [UM_K商品マスタ基本属性部].[正式商品名カナ]                    END AS 商品名カナ
		,[規格カナ] AS 規格カナ
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品カナ名_長] ELSE [UM_K商品マスタ基本属性部].[略式商品名カナ] END AS 略式商品名カナ
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_単品入数] ELSE [UM_K商品マスタ基本属性部].[入数] END AS 入数
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CAST([M_DFS商品情報_基本].[内容量] AS VARCHAR) + IsNull((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=25 AND コード = [M_DFS商品情報_基本].[内容量単位コード]), '')
			ELSE CAST([UM_K商品マスタ基本属性部].[総内容量] AS VARCHAR) + IsNull((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=25 AND コード = [UM_K商品マスタ基本属性部].[総内容量単位コード]), '')
		 END AS 総内容量
		 ,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CAST([M_DFS商品情報_基本].[内容量] AS VARCHAR)
			ELSE CAST([UM_K商品マスタ基本属性部].[総内容量] AS VARCHAR)
		 END AS 総内容量数量
		 ,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=25 AND コード = [M_DFS商品情報_基本].[内容量単位コード]) 
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=25 AND コード = [UM_K商品マスタ基本属性部].[総内容量単位コード])
		 END AS 総内容量単位
		 ,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CAST([M_DFS商品情報_ITF].[パック_中装_単品入数] AS VARCHAR) + '×' + CAST([M_DFS商品情報_ITF].[ボール数] AS VARCHAR) + '×' + CAST([M_DFS商品情報_ITF].[荷合せ数] AS VARCHAR) 
			ELSE CAST([UM_K商品マスタ基本属性部].[ボール内入数] AS VARCHAR) + '×' + CAST([UM_K商品マスタ基本属性部].[ボール数] AS VARCHAR) + '×' + CAST([UM_K商品マスタ基本属性部].[荷合せ数] AS VARCHAR)
		 END AS 荷姿
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CAST([M_DFS商品情報_ITF].[パック_中装_単品入数] AS VARCHAR)
			ELSE CAST([UM_K商品マスタ基本属性部].[ボール内入数] AS VARCHAR)
		 END AS ボール内入数
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CAST([M_DFS商品情報_ITF].[ボール数] AS VARCHAR)
			ELSE CAST([UM_K商品マスタ基本属性部].[ボール数] AS VARCHAR)
		 END AS ボール数
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CAST([M_DFS商品情報_ITF].[荷合せ数] AS VARCHAR) 
			ELSE CAST([UM_K商品マスタ基本属性部].[荷合せ数] AS VARCHAR)
		 END AS 荷合せ数
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[総重量] ELSE [UM_K商品マスタ基本属性部].[バラ重量] END バラ重量
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_重量] ELSE [UM_K商品マスタ基本属性部].[ボール重量] END ボール重量
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_重量] ELSE [UM_K商品マスタ基本属性部].[ケース重量] END ケース重量
		,[M_DFS商品情報_基本].[固形量] AS 固形量
		,[UM_K商品マスタ基本属性部].[基本属性商品部門] AS 商品部門
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[売場部門] ELSE [UM_K商品マスタ基本属性部].[売場部門] END 売場部門
		,'' AS 売場部門名称
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_基本].[カテゴリーコード_大]+[M_DFS商品情報_基本].[カテゴリーコード_中]+[M_DFS商品情報_基本].[カテゴリーコード_小] 
			ELSE [UM_K商品マスタ基本属性部].[カテゴリーコード大]+カテゴリーコード中+カテゴリーコード小
		 END AS カテゴリーコード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (CASE WHEN J_小カテゴリ.[分類名称] IS NULL THEN (CASE WHEN J_中カテゴリ.[分類名称] IS NULL THEN J_大カテゴリ.[分類名称] ELSE J_中カテゴリ.[分類名称] END) ELSE J_小カテゴリ.[分類名称] END)
			ELSE (CASE WHEN K_小カテゴリ.[分類名称] IS NULL THEN (CASE WHEN K_中カテゴリ.[分類名称] IS NULL THEN K_大カテゴリ.[分類名称] ELSE K_中カテゴリ.[分類名称] END) ELSE K_小カテゴリ.[分類名称] END)
		 END AS カテゴリー名称
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_基本].[カテゴリーコード_大]
			ELSE [UM_K商品マスタ基本属性部].[カテゴリーコード大]
		 END AS カテゴリーコード大
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN J_大カテゴリ.[分類名称]
			ELSE K_大カテゴリ.[分類名称]
		 END AS カテゴリー名称大
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_基本].[カテゴリーコード_中]
			ELSE カテゴリーコード中
		 END AS カテゴリーコード中
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN J_中カテゴリ.[分類名称]
			ELSE K_中カテゴリ.[分類名称]
		 END AS カテゴリー名称中
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_基本].[カテゴリーコード_小] 
			ELSE カテゴリーコード小
		 END AS カテゴリーコード小
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN J_小カテゴリ.[分類名称]
			ELSE K_小カテゴリ.[分類名称]
		 END AS カテゴリー名称小
		,[UM_K統計マスタ].[統計部門] + CASE [UM_K統計マスタ].[統計部門] WHEN '0' THEN ' 容器' WHEN '1' THEN ' 非食品' WHEN '2' THEN ' 加食' WHEN '3' THEN ' 酒類' WHEN '4' THEN ' 麦酒' WHEN '5' THEN ' チルド' WHEN '6' THEN ' 冷凍' WHEN '7' THEN ' 菓子' WHEN '8' THEN ' 冷菓' WHEN '9' THEN ' ビアテイスト' ELSE '' END AS 統計部門
		,[UM_K統計マスタ].[統計部門] AS 統計部門コード
		,CASE [UM_K統計マスタ].[統計部門] WHEN '0' THEN ' 容器' WHEN '1' THEN ' 非食品' WHEN '2' THEN ' 加食' WHEN '3' THEN ' 酒類' WHEN '4' THEN ' 麦酒' WHEN '5' THEN ' チルド' WHEN '6' THEN ' 冷凍' WHEN '7' THEN ' 菓子' WHEN '8' THEN ' 冷菓' WHEN '9' THEN ' ビアテイスト' ELSE '' END AS [統計部門名称]
		,[UM_K商品マスタ基本属性部].[統計コード] AS 統計コード
		,[UM_K統計マスタ].[統計漢字名称] AS 統計名称
		,[UM_K商品マスタ基本属性部].[統計開始年月日] AS 統計開始年月日
		,[UM_K統計マスタ].[予算コード] + ' ' + [UM_K予算マスタ].[予算名] AS [予算]
		,[UM_K統計マスタ].[予算コード] AS [予算コード]
		,[UM_K予算マスタ].[予算名] AS [予算名称]
		,[UM_K予算マスタ].[予算管理コード] + ' ' + [UM_K予算管理マスタ].[予算管理名] AS [予算管理]
		,[UM_K予算マスタ].[予算管理コード] AS [予算管理コード]
		,[UM_K予算管理マスタ].[予算管理名] AS [予算管理名称]
		,[UM_K予算マスタ].[予算グループコード] + ' ' + [UM_K予算グループマスタ].[予算グループ名] AS [予算グループ]
		,[UM_K予算マスタ].[予算グループコード] AS [予算グループコード]
		,[UM_K予算グループマスタ].[予算グループ名] AS [予算グループ名称]
		,[UM_K商品マスタ基本属性部].[メーカーコード] AS メーカーコード
		,[UM_Kメーカーマスタ].[メーカー漢字名称] AS メーカー名
		,[UM_Kメーカーマスタ].[メーカー名カナ] AS メーカー名カナ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE [UM_Kメーカーマスタ].[郵便番号] END AS 郵便番号
		,[UM_Kメーカーマスタ].[メーカー住所漢字] AS メーカー住所漢字
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE [UM_Kメーカーマスタ].[電話番号] END AS 電話番号
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_基本].[業務用区分] + ' ' + (CASE [M_DFS商品情報_基本].[業務用区分] WHEN '2' THEN '業務用' WHEN '3' THEN '業務用小売' ELSE '家庭用' END)
			ELSE [UM_K商品マスタ基本属性部].[業務・家庭用区分] + ' ' + (CASE [UM_K商品マスタ基本属性部].[業務・家庭用区分] WHEN '1' THEN '業務用' WHEN '2' THEN '業務用小売' ELSE '家庭用' END)
		 END AS 業務・家庭用区分
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_基本].[業務用区分]
			ELSE [UM_K商品マスタ基本属性部].[業務・家庭用区分]
		 END AS 業務・家庭用区分コード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (CASE [M_DFS商品情報_基本].[業務用区分] WHEN '2' THEN '業務用' WHEN '3' THEN '業務用小売' ELSE '家庭用' END)
			ELSE (CASE [UM_K商品マスタ基本属性部].[業務・家庭用区分] WHEN '1' THEN '業務用' WHEN '2' THEN '業務用小売' ELSE '家庭用' END)
		 END AS 業務・家庭用区分名称
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[メーカー希望小売価格] ELSE [UM_K商品マスタ基本属性部].[新メーカー希望小売バラ価格] END AS 新メーカー希望小売価格_バラ
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_酒類_調理_価格].[旧小売価格] ELSE [UM_K商品マスタ基本属性部].[旧メーカー希望小売バラ価格] END AS 旧メーカー希望小売価格_バラ
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (CASE WHEN [M_DFS商品情報_基本].[原産国コード] IS NULL THEN [M_DFS商品情報_基本].[原産国] ELSE J_原産国.[原産国] END) + ' ' + ISNULL(J_都道府県.[都道府県],'')
			ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[原産国コード] IS NULL THEN [UM_K商品マスタ基本属性部].[原産国] ELSE K_原産国.[原産国] END) + ' ' + ISNULL(K_都道府県.[都道府県], '')
		 END AS 原産国_県
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (CASE WHEN [M_DFS商品情報_基本].[原産国コード] IS NULL THEN [M_DFS商品情報_基本].[原産国] ELSE J_原産国.[原産国] END)
			ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[原産国コード] IS NULL THEN [UM_K商品マスタ基本属性部].[原産国] ELSE K_原産国.[原産国] END)
		 END AS 原産国
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN ISNULL(J_都道府県.[都道府県],'')
			ELSE ISNULL(K_都道府県.[都道府県], '')
		 END AS 県
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=28 AND コード = [M_DFS商品情報_品質_詳細1].[保存時温度帯区分]) 
			ELSE (SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=28 AND コード = [UM_K商品マスタ基本属性部].[保存方法])
		 END AS 保存方法
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT コード FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=28 AND コード = [M_DFS商品情報_品質_詳細1].[保存時温度帯区分]) 
			ELSE (SELECT コード FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=28 AND コード = [UM_K商品マスタ基本属性部].[保存方法])
		 END AS 保存方法コード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=28 AND コード = [M_DFS商品情報_品質_詳細1].[保存時温度帯区分]) 
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=28 AND コード = [UM_K商品マスタ基本属性部].[保存方法])
		 END AS 保存方法名称
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL
		    THEN [M_DFS商品情報_基本].[ＰＢ／ＮＢ分類コード] + ' ' +
		         (CASE [M_DFS商品情報_基本].[ＰＢ／ＮＢ分類コード]
			         WHEN '1' THEN 'ＮＢ'
					 WHEN '2' THEN '国分オリジナル商品'
					 WHEN '3' THEN '留型'
					 WHEN '4' THEN '手印'
					 WHEN '7' THEN 'ＦＳ'
					 WHEN '8' THEN '物流受託用'
					 WHEN '9' THEN 'PB（企業PB）'
					 ELSE ''
				  END)
		    ELSE [UM_K商品マスタ基本属性部].[PBサイン] + ' ' +
		         (CASE [UM_K商品マスタ基本属性部].[PBサイン]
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
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL
		    THEN [M_DFS商品情報_基本].[ＰＢ／ＮＢ分類コード]
		    ELSE [UM_K商品マスタ基本属性部].[PBサイン]
		 END AS PBサインコード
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
		 END AS PBサイン名称
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL
			THEN ''
			ELSE ISNULL((SELECT [コード] + ' ' + [名称] FROM [MNT_DFSマスタコードリスト] WITH (NOLOCK) WHERE [システム識別] = 'K' AND [識別CD] = 0 AND [項目番号] = 999 AND [コード] = [UM_K商品マスタ基本属性部].[予備エリア（１）]), '')
			END AS [企業PB分類]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL
			THEN ''
			ELSE ISNULL([UM_K商品マスタ基本属性部].[予備エリア（１）], '')
			END AS [企業PB分類コード]
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL
			THEN ''
			ELSE ISNULL((SELECT [名称] FROM [MNT_DFSマスタコードリスト] WITH (NOLOCK) WHERE [システム識別] = 'K' AND [識別CD] = 0 AND [項目番号] = 999 AND [コード] = [UM_K商品マスタ基本属性部].[予備エリア（１）]), '')
			END AS [企業PB分類名称] 
		,[M_DFS商品情報_その他].[リターナブルサイン] + ' ' +
		 CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (CASE WHEN [M_DFS商品情報_その他].[リターナブルサイン] = '1' THEN 'リターナブル' ELSE 'リターナブルでない' END) 
			ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[リターナブルサイン] = '1' THEN 'リターナブル' ELSE 'リターナブルでない' END) 
		 END AS 容器回収
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (CASE WHEN [M_DFS商品情報_その他].[リターナブルサイン] = '1' THEN 'あり' ELSE 'なし' END) 
			ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[リターナブルサイン] = '1' THEN 'あり' ELSE 'なし' END)
		 END AS リターナブルサイン
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (CASE WHEN [M_DFS商品情報_基本].[定貫/不定貫フラグ] = '2' THEN '不定貫' ELSE '' END) 
			ELSE (CASE WHEN [UM_K商品マスタ基本属性部].[不定貫サイン] = '5' THEN '不定貫' ELSE '' END)
		 END AS 不定貫サイン
		,ISNULL([UM_K商品マスタ基本属性部].[予備エリア（２）], '') AS デリカサイン
		,ISNULL([UM_K商品マスタ基本属性部].[予備エリア（３）], '') AS 和日配サイン
		,ISNULL([UM_K商品マスタ基本属性部].[予備エリア（５）], '') AS フロチルサイン
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカー発売日] ELSE [UM_K商品マスタ基本属性部].[発売年月日] END AS 発売年月日
		,[UM_K商品マスタ基本属性部].[リニューアル日] AS リニューアル日
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[メーカー終売日] ELSE [UM_K商品マスタ基本属性部].[終売年月日] END AS 終売年月日
		,[UM_K商品マスタ基本属性部].[有効年月日] AS 有効年月日
		,[UM_K商品マスタ基本属性部].[登録年月日] AS 登録年月日
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[最新変更日付] ELSE [UM_K商品マスタ基本属性部].[更新日] END AS 商品基本情報_最終更新日
		,[UM_K商品マスタ営業用属性部].[発売地区] AS 発売地区
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_品質_表示2].[一括表示：原材料名] ELSE [UM_K商品マスタ営業用属性部].[原材料・添加物] END AS 原材料及び添加物
		,ISNULL([SPスペック出力用1],'') + ISNULL([SPスペック出力用2],'') + ISNULL([SPスペック出力用3],'') + ISNULL([SPスペック出力用4],'') + ISNULL([SPスペック出力用5],'') + ISNULL([SPスペック出力用6],'') + ISNULL([SPスペック出力用7],'')
		 + ISNULL([SPスペック出力用8],'') + ISNULL([SPスペック出力用9],'') + ISNULL([SPスペック出力用10],'') + ISNULL([SPスペック出力用11],'') + ISNULL([SPスペック出力用12],'') + ISNULL([SPスペック出力用13],'') + ISNULL([SPスペック出力用14],'') AS SPスペック
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_基本].[商品特徴_フル] 
			ELSE (CASE WHEN ISNULL([UM_K商品マスタ営業用属性部].[メーカー商品コメント], '') = '' THEN [UM_K商品マスタ営業用属性部].[ＭＤ商品コメント] ELSE [UM_K商品マスタ営業用属性部].[メーカー商品コメント] END)
		 END AS 商品コメント
		,[UM_K商品マスタ営業用属性部].[ＭＤコメント] AS MDコメント
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[ＰＯＰコメント] ELSE [UM_K商品マスタ営業用属性部].[ＰＯＰコメント] END AS POPコメント
		,LEN(CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[ＰＯＰコメント] ELSE [UM_K商品マスタ営業用属性部].[ＰＯＰコメント] END) AS POPコメント文字数
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_その他].[広告宣伝及びそのメディア] 
			ELSE [UM_K商品マスタ営業用属性部].[広告宣伝及びそのメディア]
		 END AS 広告宣伝とメディア
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_その他].[導入予定小売業] 
			ELSE [UM_K商品マスタ営業用属性部].[導入予定小売業]
		 END AS 導入予定小売業
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_その他].[他社競合品] 
			ELSE [UM_K商品マスタ営業用属性部].[他社競合品]
		 END AS 他社競合品
		,CASE [UM_K商品マスタ営業用属性部].[商品ポジショニング] WHEN 2 THEN '定番推奨アイテム' WHEN 3 THEN '新商品・ＨＯＴアイテム' WHEN 4 THEN 'ＫＫスペシャルアイテム' ELSE '' END AS 商品ポジショニング
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=4 AND コード = [M_DFS商品情報_酒類_調理_価格].[揚げる]) AS 揚げる
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=5 AND コード = [M_DFS商品情報_酒類_調理_価格].[電子レンジ]) AS 電子レンジ
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=6 AND コード = [M_DFS商品情報_酒類_調理_価格].[フライパン]) AS フライパン
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=8 AND コード = [M_DFS商品情報_酒類_調理_価格].[コンベクションオーブン]) AS コンベクションオーブン
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=7 AND コード = [M_DFS商品情報_酒類_調理_価格].[湯煎]) AS 湯煎
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=9 AND コード = [M_DFS商品情報_酒類_調理_価格].[蒸す]) AS 蒸す
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=10 AND コード = [M_DFS商品情報_酒類_調理_価格].[煮る]) AS 煮る
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=13 AND コード = [M_DFS商品情報_酒類_調理_価格].[オーブントースター]) AS オーブントースター
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=12 AND コード = [M_DFS商品情報_酒類_調理_価格].[自然解凍]) AS 自然解凍
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=11 AND コード = [M_DFS商品情報_酒類_調理_価格].[流水解凍]) AS 流水解凍
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=14 AND コード = [M_DFS商品情報_酒類_調理_価格].[冷蔵庫解凍]) AS 冷蔵庫解凍
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=15 AND コード = [M_DFS商品情報_酒類_調理_価格].[希釈]) AS 希釈
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=51 AND コード = [M_DFS商品情報_品質_詳細1].[製造年月日・賞味期限表示方法])
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=51 AND コード = [UM_K商品マスタ基本属性部].[製造年月日・賞味期限表示方法])
		 END AS 製造年月日_賞味期限表示方法
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CAST([M_DFS商品情報_品質_詳細1].[品質保証期間値] AS VARCHAR) + (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=33 AND コード = [M_DFS商品情報_品質_詳細1].[品質保証期間単位コード])
			ELSE CAST([UM_K商品マスタ基本属性部].[鮮度管理基準期間] AS VARCHAR) + (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=49 AND コード = [UM_K商品マスタ基本属性部].[鮮度管理基準区分])
		 END AS 品質管理表示期間
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN CAST([M_DFS商品情報_品質_詳細1].[品質保証期間値] AS VARCHAR)
			ELSE CAST([UM_K商品マスタ基本属性部].[鮮度管理基準期間] AS VARCHAR)
		 END AS 品質管理表示期間数値
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=33 AND コード = [M_DFS商品情報_品質_詳細1].[品質保証期間単位コード])
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=49 AND コード = [UM_K商品マスタ基本属性部].[鮮度管理基準区分])
		 END AS 品質管理表示期間単位
		,ISNULL([UM_K商品マスタ基本属性部].[予備エリア（７）], '') + ISNULL([UM_K商品マスタ基本属性部].[予備エリア（８）], '') + ISNULL([UM_K商品マスタ基本属性部].[予備エリア（９）], '')
		 + CASE [UM_K商品マスタ基本属性部].[予備エリア（６）] WHEN 'Y' THEN '年' WHEN 'M' THEN 'ヶ月' WHEN 'D' THEN '日' ELSE '' END AS フロチル品質管理表示期間
		,ISNULL([UM_K商品マスタ基本属性部].[予備エリア（７）], '') + ISNULL([UM_K商品マスタ基本属性部].[予備エリア（８）], '') + ISNULL([UM_K商品マスタ基本属性部].[予備エリア（９）], '') AS フロチル品質管理表示期間数値
		,CASE [UM_K商品マスタ基本属性部].[予備エリア（６）] WHEN 'Y' THEN '年' WHEN 'M' THEN 'ヶ月' WHEN 'D' THEN '日' ELSE '' END AS フロチル品質管理表示期間単位
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=377 AND コード = [M_DFS商品情報_品質一般].[米トレーサビリティ対象区分]) AS 米トレーサビリティ対象区分
		,REPLACE([M_DFS商品情報_品質一般].[伝達義務対象原材料名],'$','、') AS 伝達義務対象原材料名
		,REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE([M_DFS商品情報_品質一般].[産地情報伝達方法],'$','、'),'0','商品パッケージ '),'1','Ｗｅｂサイト '),'2','お客さま相談室 '),'3','出荷伝票 '),'4','規格書・仕様書 '),'9','その他 ') AS 産地情報伝達方法
		,REPLACE([M_DFS商品情報_品質一般].[米原料産地情報],'$','、') AS 米原料産地情報
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=147 AND コード = [M_DFS商品情報_品質一般].[原型バラ単位の重量規定]) AS 原型バラ単位の重量規定
		,[M_DFS商品情報_品質一般].[原型バラ重量] AS 原型バラ重量
		,[M_DFS商品情報_品質一般].[原型バラサイズ_幅] AS 原型バラサイズ_幅
		,[M_DFS商品情報_品質一般].[原型バラサイズ_高さ] AS 原型バラサイズ_高さ
		,[M_DFS商品情報_品質一般].[原型バラサイズ_奥行] AS 原型バラサイズ_奥行
		,[M_DFS商品情報_品質一般].[原型バラの単品当たり入数目安] AS 原型バラの単品当たり入数目安
		,[M_DFS商品情報_酒類_調理_価格].[召し上がり方_利用方法] AS 召し上がり方_利用方法
		,[M_DFS商品情報_品質一般].[製造者名] AS 製造者名
		,[M_DFS商品情報_品質一般].[製造者住所] AS 製造者住所
		,[M_DFS商品情報_品質一般].[製造者電話番号] AS 製造者電話番号
		,[M_DFS商品情報_品質_詳細2].[製造者のＰＬ保険加入内容] AS 製造者のＰＬ保険加入内容
		,[M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[製造工場のアレルゲンコンタミ注意喚起] AS 製造工場のアレルゲンコンタミ注意喚起
		,[M_DFS商品情報_品質一般].[販売者名] AS 販売者名
		,[M_DFS商品情報_品質一般].[販売者住所] AS 販売者住所
		,[M_DFS商品情報_品質一般].[販売者電話番号] AS 販売者電話番号
		,[M_DFS商品情報_品質_詳細2].[販売者のＰＬ保険加入内容] AS 販売者のＰＬ保険加入内容
		,[M_DFS商品情報_品質一般].[輸入者名] AS 輸入者名
		,[M_DFS商品情報_品質一般].[輸入者住所] AS 輸入者住所
		,[M_DFS商品情報_品質一般].[輸入者電話番号] AS 輸入者電話番号
		,[M_DFS商品情報_品質一般].[加工者名] AS 加工者名
		,[M_DFS商品情報_品質一般].[加工者住所] AS 加工者住所
		,[M_DFS商品情報_品質一般].[消費者問い合わせ先] AS 消費者問い合わせ先
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：小麦]), '－') AS アレルギー物質_小麦
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：そば]), '－') AS アレルギー物質_そば
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：卵]), '－') AS アレルギー物質_卵
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：乳]), '－') AS アレルギー物質_乳
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：落花生]), '－') AS アレルギー物質_落花生
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=174 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[推奨以下のアレルギー物質確認実施]) AS 推奨以下のアレルギー物質確認実施
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：あわび]), '－') AS アレルギー物質_あわび
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いか]), '－') AS アレルギー物質_いか
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：いくら]), '－') AS アレルギー物質_いくら
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：えび]), '－') AS アレルギー物質_えび
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：オレンジ]), '－') AS アレルギー物質_オレンジ
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：かに]), '－') AS アレルギー物質_かに
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：キウイフルーツ]), '－') AS アレルギー物質_キウイフルーツ
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：牛肉]), '－') AS アレルギー物質_牛肉
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：くるみ]), '－') AS アレルギー物質_くるみ
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さけ]), '－') AS アレルギー物質_さけ
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：さば]), '－') AS アレルギー物質_さば
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：大豆]), '－') AS アレルギー物質_大豆
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：鶏肉]), '－') AS アレルギー物質_鶏肉
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：豚肉]), '－') AS アレルギー物質_豚肉
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：まつたけ]), '－') AS アレルギー物質_まつたけ
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：もも]), '－') AS アレルギー物質_もも
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：やまいも]), '－') AS アレルギー物質_やまいも
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：りんご]), '－') AS アレルギー物質_りんご
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：ゼラチン]), '－') AS アレルギー物質_ゼラチン
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：バナナ]), '－') AS アレルギー物質_バナナ
		,ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='A' AND 識別CD=0 AND 項目番号=3 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[アレルギー物質：魚介類]), '－') AS アレルギー物質_魚介類
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=196 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[主原料の遺伝子組み換え区分]) AS 主原料の遺伝子組み換え区分
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=197 AND コード = [M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[主原料の遺伝子組み換え表示の有無]) AS 主原料の遺伝子組み換え表示の有無
		,[M_DFS商品情報_品質_ｱﾚﾙｹﾞﾝ].[主原料の遺伝子組み換え義務表示] AS 主原料の遺伝子組み換え義務表示
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：分析_計算単位] AS 計算用栄養成分_分析_計算単位
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=200 AND コード = [M_DFS商品情報_品質_栄養成分].[計算用栄養成分：分析_計算区分_栄養表示基準５項目]) AS 計算用栄養成分_分析_計算区分_栄養表示基準５項目
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：エネルギー_ｋｃａｌ] AS 計算用栄養成分_エネルギー_ｋｃａｌ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：たんぱく質_ｇ] AS 計算用栄養成分_たんぱく質_ｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：脂質_ｇ] AS 計算用栄養成分_脂質_ｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：炭水化物_ｇ] AS 計算用栄養成分_炭水化物_ｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ナトリウム_ｍｇ] AS 計算用栄養成分_ナトリウム_ｍｇ
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=206 AND コード = [M_DFS商品情報_品質_栄養成分].[計算用栄養成分：分析_計算区分_栄養表示基準５項目以外]) AS 計算用栄養成分_分析_計算区分_栄養表示基準５項目以外
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：灰分_ｇ] AS 計算用栄養成分_灰分_ｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：カリウム_ｍｇ] AS 計算用栄養成分_カリウム_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：カルシウム_ｍｇ] AS 計算用栄養成分_カルシウム_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：マグネシウム_ｍｇ] AS 計算用栄養成分_マグネシウム_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：リン_ｍｇ] AS 計算用栄養成分_リン_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：鉄_ｍｇ] AS 計算用栄養成分_鉄_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：亜鉛_ｍｇ] AS 計算用栄養成分_亜鉛_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：銅_ｍｇ] AS 計算用栄養成分_銅_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：マンガン_ｍｇ] AS 計算用栄養成分_マンガン_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ビタミンＡ_μｇ] AS 計算用栄養成分_ビタミンＡ_μｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：レチノール_μｇ] AS 計算用栄養成分_レチノール_μｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：α－カロテン_μｇ] AS 計算用栄養成分_αカロテン_μｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：β－カロテン_μｇ] AS 計算用栄養成分_βカロテン_μｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：クリプトキサンチン_ｍｇ] AS 計算用栄養成分_クリプトキサンチン_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：β－カロテン当量_μｇ] AS 計算用栄養成分_βカロテン当量_μｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：レチノール当量_μｇ] AS 計算用栄養成分_レチノール当量_μｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ビタミンＤ_μｇ] AS 計算用栄養成分_ビタミンＤ_μｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ビタミンＥ_ｍｇ] AS 計算用栄養成分_ビタミンＥ_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：α－トコフェロール_ｍｇ] AS 計算用栄養成分_αトコフェロール_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：β－トコフェロール_ｍｇ] AS 計算用栄養成分_βトコフェロール_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：γ－トコフェロール_ｍｇ] AS 計算用栄養成分_γトコフェロール_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：δ－トコフェロール_ｍｇ] AS 計算用栄養成分_δトコフェロール_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ビタミンＫ_μｇ] AS 計算用栄養成分_ビタミンＫ_μｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ビタミンＢ１_ｍｇ] AS 計算用栄養成分_ビタミンＢ１_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ビタミンＢ２_ｍｇ] AS 計算用栄養成分_ビタミンＢ２_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ナイアシン_ｍｇ] AS 計算用栄養成分_ナイアシン_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ビタミンＢ６_ｍｇ] AS 計算用栄養成分_ビタミンＢ６_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ビタミンＢ１２_μｇ] AS 計算用栄養成分_ビタミンＢ１２_μｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：葉酸_μｇ] AS 計算用栄養成分_葉酸_μｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：パントテン酸_ｍｇ] AS 計算用栄養成分_パントテン酸_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ビタミンＣ_ｍｇ] AS 計算用栄養成分_ビタミンＣ_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：飽和脂肪酸_ｇ] AS 計算用栄養成分_飽和脂肪酸_ｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：一価不飽和脂肪酸_ｇ] AS 計算用栄養成分_一価不飽和脂肪酸_ｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：多価不飽和脂肪酸_ｇ] AS 計算用栄養成分_多価不飽和脂肪酸_ｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：コレステロール_ｍｇ] AS 計算用栄養成分_コレステロール_ｍｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：水溶性食物繊維_ｇ] AS 計算用栄養成分_水溶性食物繊維_ｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：不水溶性食物繊維_ｇ] AS 計算用栄養成分_不水溶性食物繊維_ｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：食物繊維総量_ｇ] AS 計算用栄養成分_食物繊維総量_ｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：糖質_ｇ] AS 計算用栄養成分_糖質_ｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：食塩相当量_ｇ] AS 計算用栄養成分_食塩相当量_ｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ショ糖_ｇ] AS 計算用栄養成分_ショ糖_ｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：クロム_μｇ] AS 計算用栄養成分_クロム_μｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：セレン_μｇ] AS 計算用栄養成分_セレン_μｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ヨウ素_μｇ] AS 計算用栄養成分_ヨウ素_μｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：ビオチン_μｇ] AS 計算用栄養成分_ビオチン_μｇ
		,[M_DFS商品情報_品質_栄養成分].[計算用栄養成分：糖類_ｇ] AS 計算用栄養成分_糖類_ｇ
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=253 AND コード = [M_DFS商品情報_品質_栄養成分].[栄養成分表示の有無]) AS 栄養成分表示の有無
		,[M_DFS商品情報_品質_栄養成分].[栄養成分強調表示] AS 栄養成分強調表示
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：分析_計算単位] AS 表示栄養成分_分析_計算単位
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=256 AND コード = [M_DFS商品情報_品質_栄養成分].[表示栄養成分：分析_計算区分]) AS 表示栄養成分_分析_計算区分
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：エネルギー] AS 表示栄養成分_エネルギー
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：たんぱく質] AS 表示栄養成分_たんぱく質
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：脂質] AS 表示栄養成分_脂質
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：炭水化物] AS 表示栄養成分_炭水化物
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：ナトリウム] AS 表示栄養成分_ナトリウム
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：灰分] AS 表示栄養成分_灰分
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：カリウム] AS 表示栄養成分_カリウム
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：カルシウム] AS 表示栄養成分_カルシウム
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：マグネシウム] AS 表示栄養成分_マグネシウム
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：リン] AS 表示栄養成分_リン
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：鉄] AS 表示栄養成分_鉄
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：亜鉛] AS 表示栄養成分_亜鉛
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：銅] AS 表示栄養成分_銅
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：マンガン] AS 表示栄養成分_マンガン
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：ビタミンＡ] AS 表示栄養成分_ビタミンＡ
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：レチノール] AS 表示栄養成分_レチノール
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：α－カロテン] AS 表示栄養成分_αカロテン
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：β－カロテン] AS 表示栄養成分_βカロテン
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：クリプトキサンチン] AS 表示栄養成分_クリプトキサンチン
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：β－カロテン当量] AS 表示栄養成分_βカロテン当量
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：レチノール当量] AS 表示栄養成分_レチノール当量
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：ビタミンＤ] AS 表示栄養成分_ビタミンＤ
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：ビタミンＥ] AS 表示栄養成分_ビタミンＥ
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：α－トコフェロール] AS 表示栄養成分_αトコフェロール
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：β－トコフェロール] AS 表示栄養成分_βトコフェロール
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：γ－トコフェロール] AS 表示栄養成分_γトコフェロール
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：δ－トコフェロール] AS 表示栄養成分_δトコフェロール
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：ビタミンＫ] AS 表示栄養成分_ビタミンＫ
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：ビタミンＢ１] AS 表示栄養成分_ビタミンＢ１
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：ビタミンＢ２] AS 表示栄養成分_ビタミンＢ２
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：ナイアシン] AS 表示栄養成分_ナイアシン
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：ビタミンＢ６] AS 表示栄養成分_ビタミンＢ６
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：ビタミンＢ１２] AS 表示栄養成分_ビタミンＢ１２
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：葉酸] AS 表示栄養成分_葉酸
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：パントテン酸] AS 表示栄養成分_パントテン酸
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：ビタミンＣ] AS 表示栄養成分_ビタミンＣ
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：飽和脂肪酸] AS 表示栄養成分_飽和脂肪酸
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：一価不飽和脂肪酸] AS 表示栄養成分_一価不飽和脂肪酸
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：多価不飽和脂肪酸] AS 表示栄養成分_多価不飽和脂肪酸
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：コレステロール] AS 表示栄養成分_コレステロール
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：水溶性食物繊維] AS 表示栄養成分_水溶性食物繊維
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：不溶性食物繊維] AS 表示栄養成分_不溶性食物繊維
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：食物繊維総量] AS 表示栄養成分_食物繊維総量
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：糖質] AS 表示栄養成分_糖質
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：食塩相当量] AS 表示栄養成分_食塩相当量
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：ショ糖] AS 表示栄養成分_ショ糖
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：クロム] AS 表示栄養成分_クロム
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：セレン] AS 表示栄養成分_セレン
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：ヨウ素] AS 表示栄養成分_ヨウ素
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：ビオチン] AS 表示栄養成分_ビオチン
		,[M_DFS商品情報_品質_栄養成分].[表示栄養成分：糖類] AS 表示栄養成分_糖類
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=308 AND コード = [M_DFS商品情報_品質_表示2].[容器材質表示の有無]) AS 容器材質表示の有無
		,[M_DFS商品情報_品質_表示2].[使用資材] AS 使用資材
		,[M_DFS商品情報_品質_表示2].[使用資材_部位名] AS 使用資材_部位名
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=315 AND コード = [M_DFS商品情報_品質_表示1].[一括表示の有無]) AS 一括表示の有無
		,[M_DFS商品情報_品質_表示1].[一括表示：名称区分] AS 一括表示_名称区分
		,[M_DFS商品情報_品質_表示1].[一括表示：名称] AS 一括表示_名称
		,[M_DFS商品情報_品質_表示1].[一括表示：内容量] AS 一括表示_内容量
		,[M_DFS商品情報_品質_表示1].[内容量表示_カナ] AS 内容量表示_カナ
		,[M_DFS商品情報_品質_表示1].[一括表示：固形量] AS 一括表示_固形量
		,[M_DFS商品情報_品質_表示1].[一括表示：内容総量] AS 一括表示_内容総量
		,[M_DFS商品情報_品質_表示1].[一括表示：保存方法] AS 一括表示_保存方法
		,[M_DFS商品情報_品質_表示2].[一括表示：原料原産地名] AS 一括表示_原料原産地名
		,[M_DFS商品情報_品質_表示1].[一括表示：使用上の注意] AS 一括表示_使用上の注意
		,[M_DFS商品情報_品質_表示1].[一括表示：使用方法] AS 一括表示_使用方法
		,[M_DFS商品情報_品質_表示1].[一括表示：殺菌方法] AS 一括表示_殺菌方法
		,[M_DFS商品情報_品質_表示1].[一括表示：凍結前加熱の有無] AS 一括表示_凍結前加熱の有無
		,[M_DFS商品情報_品質_表示1].[一括表示：加熱調理の必要性] AS 一括表示_加熱調理の必要性
		,[M_DFS商品情報_品質_表示1].[一括表示：でん粉含有量] AS 一括表示_でん粉含有量
		,[M_DFS商品情報_品質_表示1].[一括表示：無脂乳固形分] AS 一括表示_無脂乳固形分
		,[M_DFS商品情報_品質_表示1].[一括表示：乳脂肪分] AS 一括表示_乳脂肪分
		,[M_DFS商品情報_品質_表示1].[一括表示：期限] AS 一括表示_期限
		,[M_DFS商品情報_品質_表示1].[一括表示：その他表示] AS 一括表示_その他表示
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=335 AND コード = [M_DFS商品情報_品質_表示2].[産地表示対象原材料の有無]) AS 産地表示対象原材料の有無
		,[M_DFS商品情報_品質_表示2].[産地表示対象原材料の名称] AS 産地表示対象原材料の名称
		,[M_DFS商品情報_品質_表示2].[産地表示対象原材料の産地] AS 産地表示対象原材料の産地
		,[M_DFS商品情報_品質_表示2].[対象原材料に占める表示産地原材料の割合] AS 対象原材料に占める表示産地原材料の割合
		,[M_DFS商品情報_品質一般].[品質情報作成承認日] AS 品質情報作成承認日
		,[M_DFS商品情報_品質_詳細1].[品質系_栄養情報の更新日] AS 品質系_栄養情報の更新日
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=341 AND コード = [M_DFS商品情報_品質一般].[品質保持剤の有無]) AS 品質保持剤の有無
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=342 AND コード = [M_DFS商品情報_品質一般].[有機_特定栽培表示]) AS 有機_特定栽培表示
		,[M_DFS商品情報_品質一般].[警告_ＰＬ対応表示] AS 警告_ＰＬ対応表示
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=344 AND コード = [M_DFS商品情報_品質一般].[病者用食品]) AS 病者用食品
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=345 AND コード = [M_DFS商品情報_品質一般].[妊産婦、授乳婦用調製粉乳]) AS 妊産婦授乳婦用調製粉乳
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=346 AND コード = [M_DFS商品情報_品質一般].[乳幼児用調製粉乳]) AS 乳幼児用調製粉乳
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=347 AND コード = [M_DFS商品情報_品質一般].[えん下困難者用食品_高齢者用食品]) AS えん下困難者用食品_高齢者用食品
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=348 AND コード = [M_DFS商品情報_品質一般].[特定保健用食品]) AS 特定保健用食品
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=349 AND コード = [M_DFS商品情報_品質一般].[栄養機能食品]) AS 栄養機能食品
		,[M_DFS商品情報_品質一般].[特別用途食品等の商品コメント] AS 特別用途食品等の商品コメント
		,[M_DFS商品情報_品質_詳細1].[原材料_個別] AS 原材料_個別
		,[M_DFS商品情報_品質_詳細1].[原材料_個別_の配合比率] AS 原材料_個別_の配合比率
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=354 AND コード = [M_DFS商品情報_品質_詳細1].[自社検査室の有無]) AS 自社検査室の有無
		,@varKaikeiTani AS 会計単位
		,@varKaikeiTaniNm AS 会計単位名
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE [UM_K商品マスタ会計単位別属性部].[会計単位商品部門] END AS 会計単位商品部門
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE [UM_K商品マスタ会計単位別属性部].[ローカル統計コード] END AS ローカル統計コード
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE [UM_K商品マスタ仕入先別属性部].[新_適用開始日] END AS 新_適用開始日
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE [UM_K商品マスタ仕入先別属性部].[新_仕入先コード] END AS 新_仕入先コード
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE (CASE WHEN (ISNULL([新仕入先].[新_適用開始日],'') <= @varKijunbi) THEN 新仕入先.[新_社名・屋号漢字]+' '+新仕入先.[新_口座細分名漢字] ELSE 新仕入先.[旧_社名・屋号漢字]+' '+新仕入先.[旧_口座細分名漢字] END) END AS 新_仕入先名
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE (CASE WHEN (ISNULL([新仕入先].[新_適用開始日],'') <= @varKijunbi) THEN 新仕入先.[新_仕入先名カナ] ELSE 新仕入先.[旧_仕入先名カナ] END) END AS 新_仕入先名カナ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE [UM_K商品マスタ仕入先別属性部].[旧_仕入先コード] END AS 旧_仕入先コード
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE (CASE WHEN (ISNULL([旧仕入先].[新_適用開始日],'') <= @varKijunbi) THEN 旧仕入先.[新_社名・屋号漢字]+' '+旧仕入先.[新_口座細分名漢字] ELSE 旧仕入先.[旧_社名・屋号漢字]+' '+旧仕入先.[旧_口座細分名漢字] END) END AS 旧_仕入先名
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE (CASE WHEN (ISNULL([旧仕入先].[新_適用開始日],'') <= @varKijunbi) THEN 旧仕入先.[新_仕入先名カナ] ELSE 旧仕入先.[旧_仕入先名カナ] END) END AS 旧_仕入先名カナ
		,(CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi) THEN 新仕入先.[郵便番号] ELSE 旧仕入先.[郵便番号] END) AS 郵便番号
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE (CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi) THEN 新仕入先.[住所漢字] ELSE 旧仕入先.[住所漢字] END) END AS 住所漢字
		,(CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi) THEN 新仕入先.[電話番号] ELSE 旧仕入先.[電話番号] END) AS 電話番号
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ仕入単価] END AS 新_仕入単価バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ会員店単価] END AS 新_会員店単価バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ大卸単価] END AS 新_大卸単価バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ卸単価] END AS 新_卸単価バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ単価５] END AS 新_単価５バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_バラ単価６] END AS 新_単価６バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN '' 
			ELSE 
				CASE WHEN NOT [UM_K商品マスタ基本属性部].[JIコード] IS NULL
					THEN CASE WHEN ISNULL([UM_K商品マスタ仕入先別属性部].[新_バラ小売単価], 0) <> 0
						THEN dbo.fn_FormatNumeric([UM_K商品マスタ仕入先別属性部].[新_バラ小売単価])
						ELSE CASE WHEN [UM_K商品マスタ基本属性部].[新オープン価格フラグ] = '1'
							THEN 'ｵｰﾌﾟﾝ価格' ELSE dbo.fn_FormatNumeric([UM_K商品マスタ基本属性部].[新メーカー希望小売バラ価格])
						END
					END
					ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[JIコード] IS NULL
						THEN ''
						ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[オープン価格サイン] = '1'
							THEN 'ｵｰﾌﾟﾝ価格' ELSE dbo.fn_FormatNumeric([M_DFS商品情報_酒類_調理_価格].[メーカー希望小売価格])
						END
					END
				END
		END AS [新_小売単価バラ]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース仕入単価] END AS 新_仕入単価ケース
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース会員店単価] END AS 新_会員店単価ケース
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース大卸単価] END AS 新_大卸単価ケース
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース卸単価] END AS 新_卸単価ケース
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース単価５] END AS 新_単価５ケース
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース単価６] END AS 新_単価６ケース
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_ケース小売単価] END AS 新_小売単価ケース
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ仕入単価] END AS 旧_仕入単価バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ会員店単価] END AS 旧_会員店単価バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ大卸単価] END AS 旧_大卸単価バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ卸単価] END AS 旧_卸単価バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ単価５] END AS 旧_単価５バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ単価６] END AS 旧_単価６バラ
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' 
			THEN '' 
			ELSE CASE WHEN NOT [UM_K商品マスタ基本属性部].[JIコード] IS NULL
					THEN CASE WHEN ISNULL([UM_K商品マスタ仕入先別属性部].[旧_バラ小売単価], 0) <> 0
						THEN dbo.fn_FormatNumeric([UM_K商品マスタ仕入先別属性部].[旧_バラ小売単価])
						ELSE CASE WHEN [UM_K商品マスタ基本属性部].[旧オープン価格フラグ] = '1'
							THEN 'ｵｰﾌﾟﾝ価格' ELSE dbo.fn_FormatNumeric([UM_K商品マスタ基本属性部].[旧メーカー希望小売バラ価格])
						END
					END
					ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[JIコード] IS NULL
						THEN ''
						ELSE CASE WHEN [M_DFS商品情報_酒類_調理_価格].[オープン価格サイン] = '1'
							THEN 'ｵｰﾌﾟﾝ価格' ELSE dbo.fn_FormatNumeric([M_DFS商品情報_酒類_調理_価格].[旧小売価格])
						END
					END
				END
		END AS [旧_小売単価バラ]
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_ケース仕入単価] END AS 旧_仕入単価ケース
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_ケース会員店単価] END AS 旧_会員店単価ケース
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_ケース大卸単価] END AS 旧_大卸単価ケース
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_ケース卸単価] END AS 旧_卸単価ケース
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_ケース単価５] END AS 旧_単価５ケース
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_ケース単価６] END AS 旧_単価６ケース
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[旧_ケース小売単価] END AS 旧_小売単価ケース
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=4 AND 項目番号=30 AND コード = [UM_K商品マスタ仕入先別属性部].[新_商品税区分]) END AS 新_消費税区分
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=4 AND 項目番号=56 AND コード = [UM_K商品マスタ仕入先別属性部].[旧_商品税区分]) END AS 旧_消費税区分
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_箱代] END AS 箱代
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE [UM_K商品マスタ仕入先別属性部].[新_瓶・樽代] END AS 瓶_樽代
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE [UM_K商品マスタ会計単位別属性部].[更新日] END AS 会計単位情報_最終更新日
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=123 AND コード = [M_DFS商品情報_酒類_調理_価格].[酒類味分類])
			ELSE (SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=101 AND コード = [UM_K商品マスタ基本属性部].[酒類分類コード大])
		 END AS 酒類_味
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT コード FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=123 AND コード = [M_DFS商品情報_酒類_調理_価格].[酒類味分類])
			ELSE (SELECT コード FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=101 AND コード = [UM_K商品マスタ基本属性部].[酒類分類コード大])
		 END AS 酒類_味コード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=123 AND コード = [M_DFS商品情報_酒類_調理_価格].[酒類味分類])
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=101 AND コード = [UM_K商品マスタ基本属性部].[酒類分類コード大])
		 END AS 酒類_味名称
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN ISNULL((SELECT コード + ' ' FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=118 AND コード = [M_DFS商品情報_酒類_調理_価格].[製法品質表示コード]), '')
				+ISNULL((SELECT コード + ' ' FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=114 AND コード = [M_DFS商品情報_酒類_調理_価格].[ワインカラー]), '')
				+ISNULL((SELECT コード + ' ' FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=129 AND コード = [M_DFS商品情報_酒類_調理_価格].[洋酒分類]), '')
				+ISNULL((SELECT 名称 + ' ' FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=118 AND コード = [M_DFS商品情報_酒類_調理_価格].[製法品質表示コード]), '')
				+ISNULL((SELECT 名称 + ' ' FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=114 AND コード = [M_DFS商品情報_酒類_調理_価格].[ワインカラー]), '')
				+ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=129 AND コード = [M_DFS商品情報_酒類_調理_価格].[洋酒分類]), '')
			ELSE (SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=102 AND コード = [UM_K商品マスタ基本属性部].[酒類分類コード中])
		 END AS 酒類_タイプⅠ
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN ISNULL((SELECT コード + ' ' FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=118 AND コード = [M_DFS商品情報_酒類_調理_価格].[製法品質表示コード]), '')
				+ISNULL((SELECT コード + ' ' FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=114 AND コード = [M_DFS商品情報_酒類_調理_価格].[ワインカラー]), '')
				+ISNULL((SELECT コード FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=129 AND コード = [M_DFS商品情報_酒類_調理_価格].[洋酒分類]), '')
			ELSE (SELECT コード FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=102 AND コード = [UM_K商品マスタ基本属性部].[酒類分類コード中])
		 END AS 酒類_タイプⅠコード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN ISNULL((SELECT 名称 + ' ' FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=118 AND コード = [M_DFS商品情報_酒類_調理_価格].[製法品質表示コード]), '')
				+ISNULL((SELECT 名称 + ' ' FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=114 AND コード = [M_DFS商品情報_酒類_調理_価格].[ワインカラー]), '')
				+ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=129 AND コード = [M_DFS商品情報_酒類_調理_価格].[洋酒分類]), '')
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=102 AND コード = [UM_K商品マスタ基本属性部].[酒類分類コード中])
		 END AS 酒類_タイプⅠ名称
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN ISNULL((SELECT コード + ' ' FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=119 AND コード = [M_DFS商品情報_酒類_調理_価格].[製法品質内訳コード]), '')
				+ISNULL((SELECT コード + ' ' FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=116 AND コード = [M_DFS商品情報_酒類_調理_価格].[ワイン分類]), '')
				+ISNULL((SELECT 名称 + ' ' FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=119 AND コード = [M_DFS商品情報_酒類_調理_価格].[製法品質内訳コード]), '')
				+ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=116 AND コード = [M_DFS商品情報_酒類_調理_価格].[ワイン分類]), '')
			ELSE (SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=103 AND コード = [UM_K商品マスタ基本属性部].[酒類分類コード小])
		 END AS 酒類_タイプⅡ
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN ISNULL((SELECT コード + ' ' FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=119 AND コード = [M_DFS商品情報_酒類_調理_価格].[製法品質内訳コード]), '')
				+ISNULL((SELECT コード FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=116 AND コード = [M_DFS商品情報_酒類_調理_価格].[ワイン分類]), '')
			ELSE (SELECT コード FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=103 AND コード = [UM_K商品マスタ基本属性部].[酒類分類コード小])
		 END AS 酒類_タイプⅡコード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN ISNULL((SELECT 名称 + ' ' FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=119 AND コード = [M_DFS商品情報_酒類_調理_価格].[製法品質内訳コード]), '')
				+ISNULL((SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=116 AND コード = [M_DFS商品情報_酒類_調理_価格].[ワイン分類]), '')
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=103 AND コード = [UM_K商品マスタ基本属性部].[酒類分類コード小])
		 END AS 酒類_タイプⅡ名称
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_酒類_調理_価格].[アルコール分] 
			ELSE [UM_K商品マスタ基本属性部].[アルコール度数]
		 END AS アルコール度数
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=111 AND コード = [M_DFS商品情報_酒類_調理_価格].[酒類分類])
			ELSE (SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=111 AND コード = [UM_K商品マスタ基本属性部].[酒類種別コード]+[UM_K商品マスタ基本属性部].[酒類度数コード])
		 END AS 酒類種別
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT コード FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=111 AND コード = [M_DFS商品情報_酒類_調理_価格].[酒類分類])
			ELSE (SELECT コード FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=111 AND コード = [UM_K商品マスタ基本属性部].[酒類種別コード]+[UM_K商品マスタ基本属性部].[酒類度数コード])
		 END AS 酒類種別コード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=111 AND コード = [M_DFS商品情報_酒類_調理_価格].[酒類分類])
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=111 AND コード = [UM_K商品マスタ基本属性部].[酒類種別コード]+[UM_K商品マスタ基本属性部].[酒類度数コード])
		 END AS 酒類種別名称
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_酒類_調理_価格].[エキス分] 
			ELSE [UM_K商品マスタ基本属性部].[エキス分]
		 END AS エキス分
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_酒類_調理_価格].[酸度] 
			ELSE [UM_K商品マスタ基本属性部].[酸度]
		 END AS 酸度_日本酒
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_酒類_調理_価格].[日本酒度] 
			ELSE [UM_K商品マスタ基本属性部].[日本酒度]
		 END AS 日本酒度
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=114 AND コード = [M_DFS商品情報_酒類_調理_価格].[ワインカラー])
			ELSE (SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=114 AND コード = [UM_K商品マスタ基本属性部].[色区分])
		 END AS 色_ワイン
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT コード FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=114 AND コード = [M_DFS商品情報_酒類_調理_価格].[ワインカラー])
			ELSE (SELECT コード FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=114 AND コード = [UM_K商品マスタ基本属性部].[色区分])
		 END AS 色_ワインコード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=114 AND コード = [M_DFS商品情報_酒類_調理_価格].[ワインカラー])
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=114 AND コード = [UM_K商品マスタ基本属性部].[色区分])
		 END AS 色_ワイン名称
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_酒類_調理_価格].[清酒麹米名] 
			ELSE [UM_K商品マスタ基本属性部].[麹米]
		 END AS 麹米
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN [M_DFS商品情報_酒類_調理_価格].[清酒掛米名] 
			ELSE [UM_K商品マスタ基本属性部].[掛米]
		 END AS 掛米
		,CASE WHEN [UM_K商品マスタ営業用属性部].[受注締時刻] = 0 AND [UM_K商品マスタ営業用属性部].[到着日数] = 0
			THEN ''
			ELSE CAST(CAST(ROUND([UM_K商品マスタ営業用属性部].[受注締時刻] / 100,0,1) AS NUMERIC(2,0)) AS VARCHAR) + '：' + RIGHT('00' + CAST([UM_K商品マスタ営業用属性部].[受注締時刻] AS VARCHAR), 2) + ' 時受注締 ' + CAST([UM_K商品マスタ営業用属性部].[到着日数] AS VARCHAR) + ' 日後着'
		 END AS リードタイム
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_その他].[配送ロット] ELSE [UM_K商品マスタ基本属性部].[配送ロット] END AS 配送ロット
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=26 AND コード = [M_DFS商品情報_基本].[内容物容器形態コード])
			ELSE (SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=26 AND コード = [UM_K商品マスタ基本属性部].[内容物容器形態コード])
		 END AS 容器形態
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT コード FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=26 AND コード = [M_DFS商品情報_基本].[内容物容器形態コード])
			ELSE (SELECT コード FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=26 AND コード = [UM_K商品マスタ基本属性部].[内容物容器形態コード])
		 END AS 容器形態コード
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL 
			THEN (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=26 AND コード = [M_DFS商品情報_基本].[内容物容器形態コード])
			ELSE (SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='F' AND 識別CD=0 AND 項目番号=26 AND コード = [UM_K商品マスタ基本属性部].[内容物容器形態コード])
		 END AS 容器形態名称
		,(SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=44 AND コード = [UM_K商品マスタ基本属性部].[国分容器コード]) AS 国分容器形態
		,(SELECT コード FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=44 AND コード = [UM_K商品マスタ基本属性部].[国分容器コード]) AS 国分容器形態コード
		,(SELECT 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=44 AND コード = [UM_K商品マスタ基本属性部].[国分容器コード]) AS 国分容器形態名称
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_縦] ELSE [UM_K商品マスタ基本属性部].[ケース縦寸法] END ケースサイズ_縦
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_横] ELSE [UM_K商品マスタ基本属性部].[ケース横寸法] END ケースサイズ_横
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[ケース_外装_サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[ケース高さ寸法] END ケースサイズ_高さ
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_奥行] ELSE [UM_K商品マスタ基本属性部].[バラ縦寸法] END バラサイズ_縦
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_幅] ELSE [UM_K商品マスタ基本属性部].[バラ横寸法] END バラサイズ_横
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[商品サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[バラ高さ寸法] END バラサイズ_高さ
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_縦] ELSE [UM_K商品マスタ基本属性部].[ボール縦寸法] END ボールサイズ_縦
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_横] ELSE [UM_K商品マスタ基本属性部].[ボール横寸法] END ボールサイズ_横
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_ITF].[パック_中装_サイズ_高さ] ELSE [UM_K商品マスタ基本属性部].[ボール高さ寸法] END ボールサイズ_高さ
		--消費税関係項目（Rev 20.8.19 追加）
		,(SELECT コード + ' ' + 名称 FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=301 AND コード = [UM_K商品マスタ基本属性部].[予備エリア（１０）]) AS KK消費税課税区分
		,(SELECT コード              FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=301 AND コード = [UM_K商品マスタ基本属性部].[予備エリア（１０）]) AS KK消費税課税区分コード
		,(SELECT 名称                FROM MNT_DFSマスタコードリスト WHERE システム識別='K' AND 識別CD=0 AND 項目番号=301 AND コード = [UM_K商品マスタ基本属性部].[予備エリア（１０）]) AS KK消費税課税区分名称
		,CASE WHEN [UM_K商品マスタ基本属性部].[消費税率] IS NULL 
	          THEN ''
	          ELSE Format(CASE WHEN [UM_K商品マスタ基本属性部].[消費税率開始年月日] <= Replace(@varKijunbi,'/','') THEN [UM_K商品マスタ基本属性部].[消費税率] ELSE [UM_K商品マスタ基本属性部].[旧消費税率] END, '#.#') + '%'
	       END AS 消費税率
		--見積情報専用項目
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [ブランド名_漢字] + ' ' + [M_DFS商品情報_基本].[商品名_長] ELSE [UM_K商品マスタ基本属性部].[商品名漢字] END AS 商品名称
		,CASE WHEN [UM_K商品マスタ基本属性部].[JIコード] IS NULL THEN [M_DFS商品情報_基本].[規格_漢字] ELSE [UM_K商品マスタ基本属性部].[規格漢字] END AS 規格
		,[UM_K商品マスタ基本属性部].[鮮度管理基準期間] AS 賞味期間
		,CASE [UM_K商品マスタ基本属性部].[鮮度管理基準区分]
		      WHEN 'Y' THEN 1
		      WHEN 'M' THEN 2
		      WHEN 'D' THEN 3
		      ELSE NULL
		  END AS 賞味期間単位
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE (CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi) THEN [UM_K商品マスタ仕入先別属性部].[新_仕入先コード] ELSE [UM_K商品マスタ仕入先別属性部].[旧_仕入先コード] END) END AS 仕入先コード
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN '' ELSE (CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi) THEN [新仕入先].[検索用仕入先名漢字名] ELSE [旧仕入先].[検索用仕入先名漢字名] END) END AS 仕入先表示名称
		,CASE WHEN [UM_K商品マスタ会計単位別属性部].[削除フラグ]='2' THEN NULL ELSE (CASE WHEN (ISNULL([UM_K商品マスタ仕入先別属性部].[新_適用開始日],'') <= @varKijunbi) THEN [UM_K商品マスタ仕入先別属性部].[新_バラ仕入単価] ELSE [UM_K商品マスタ仕入先別属性部].[旧_バラ仕入単価] END) END AS 生販単価
		,CASE WHEN [MNT_DFS画像PATH].[画像保存path] = 'noimage.jpg'
		      THEN ''
              ELSE 'https://www.f-aspit.com/aspit/safetyfood/sf/files/' + Replace([MNT_DFS画像PATH].[画像保存path], '\', '/')
		  END AS [商品画像パス]
		,[MNT_DFS画像PATH].[画像パス取得元JIコード] AS 商品画像パス取得元JIコード
		,ISNULL(MNT_注意アイコン管理.CSV出力文言,'') AS MD問合せ

	FROM [WM_DFS検索結果]
		LEFT JOIN [UM_K商品マスタ基本属性部]
			   ON [UM_K商品マスタ基本属性部].[仕入先CD] = @varShiiresakiCd
			  AND [UM_K商品マスタ基本属性部].[グループコード] = @varGroupCd
			  AND [UM_K商品マスタ基本属性部].[JIコード] = [WM_DFS検索結果].[JIコード]
		LEFT JOIN [MNT_DFS画像PATH]
			   ON [MNT_DFS画像PATH].[仕入先CD] = @varShiiresakiCd
			  AND [MNT_DFS画像PATH].[JIコード] = [WM_DFS検索結果].[JIコード]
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
		LEFT JOIN [UM_K予算マスタ]
			   ON [UM_K予算マスタ].[仕入先CD]       = [UM_K統計マスタ].[仕入先CD]
			  AND [UM_K予算マスタ].[グループコード] = [UM_K統計マスタ].[グループコード]
			  AND [UM_K予算マスタ].[予算コード]     = [UM_K統計マスタ].[予算コード]
		LEFT JOIN [UM_K予算管理マスタ]
			   ON [UM_K予算管理マスタ].[仕入先CD]       = [UM_K予算マスタ].[仕入先CD]
			  AND [UM_K予算管理マスタ].[グループコード] = [UM_K予算マスタ].[グループコード]
			  AND [UM_K予算管理マスタ].[予算管理コード] = [UM_K予算マスタ].[予算管理コード]
		LEFT JOIN [UM_K予算グループマスタ]
			   ON [UM_K予算グループマスタ].[仕入先CD]           = [UM_K予算マスタ].[仕入先CD]
			  AND [UM_K予算グループマスタ].[グループコード]     = [UM_K予算マスタ].[グループコード]
			  AND [UM_K予算グループマスタ].[予算グループコード] = [UM_K予算マスタ].[予算グループコード]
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
		LEFT JOIN UM_K要注意仕入先商品 WITH(NOLOCK)
			   ON UM_K要注意仕入先商品.仕入先CD = UM_K商品マスタ基本属性部.仕入先CD
			  AND UM_K要注意仕入先商品.商品コード = UM_K商品マスタ基本属性部.国分商品コード
			  AND UM_K要注意仕入先商品.会計単位 = CASE WHEN @varYobiArea = '' THEN '' ELSE @varKaikeiTani END
		LEFT JOIN MNT_注意アイコン管理 WITH(NOLOCK)
			   ON MNT_注意アイコン管理 .管理コード =  UM_K要注意仕入先商品.予備ﾌﾗｸﾞ1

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
