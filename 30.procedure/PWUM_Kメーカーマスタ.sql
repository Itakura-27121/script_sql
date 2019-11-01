if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_Kメーカーマスタ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_Kメーカーマスタ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE PWUM_Kメーカーマスタ
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_Kメーカーマスタ
 *	機能概要	: WUM_Kメーカーマスタ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varProcessId		: プロセスID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *	戻値		: なし
 *	備考		: 
 *	更新履歴	: Rev 11.9.9 新規作成 by 吉村
 *				: Rev 12.11.27 トランザクションをプロシージャの外へ by 吉村
 ************************************************************************/
DECLARE @varUserId		varchar(10)		/* 更新ﾕｰｻﾞID */
DECLARE @varUpdateDate	varchar(19)		/* 更新日付 */
DECLARE @return_value	int
	
	SET @varUserId='SFP200'
	SET @varUpdateDate=SUBSTRING(@varCreateDate,1,4)+'/'+SUBSTRING(@varCreateDate,5,2)+'/'+SUBSTRING(@varCreateDate,7,2)+' '+SUBSTRING(@varCreateDate,9,2)+':'+SUBSTRING(@varCreateDate,11,2)+':'+SUBSTRING(@varCreateDate,13,2)
	
	
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	-- WK→マスタへデータ取込
	--＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝＝--
	
	---------------------------------------------------------
	-- UM_Kメーカーマスタ
	---------------------------------------------------------
	-- 削除処理
--	DELETE FROM [UM_Kメーカーマスタ] 
--	WHERE [UM_Kメーカーマスタ].[仕入先CD] = @varShiiresakiCd
	TRUNCATE TABLE [UM_Kメーカーマスタ]
	
	IF @@error <> 0 GOTO Error_RollBack
	
	-- 登録処理
	INSERT INTO [UM_Kメーカーマスタ]
		([仕入先CD]
		,[メーカーコード]
		,[メーカー名_検索用]
		,[メーカー名カナ]
		,[メーカー漢字名称]
		,[メーカー住所漢字]
		,[郵便番号]
		,[電話番号]
		,[ＳＤＰメーカーコード]
		,[備考]
		,[代表JANメーカーコード]
		,[ＥＤＩメーカーコード]
		,[自社区分]
		,[メーカー特徴]
		,[プログラムID]
		,[入力担当者ID]
		,[入力端末ID]
		,[作成日]
		,[更新日]
		,[マシン日付]
		,[マシン時刻]
		,[削除フラグ]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		 @varShiiresakiCd
		,dbo.fn_Trim([メーカーコード])
		,dbo.fn_Trim([メーカー名カナ]) + ' ' + dbo.fn_ZTrim([メーカー漢字名称])
		,dbo.fn_Trim([メーカー名カナ])
		,dbo.fn_ZTrim([メーカー漢字名称])
		,dbo.fn_ZTrim([メーカー住所漢字])
		,dbo.fn_Trim([郵便番号])
		,dbo.fn_Trim([電話番号])
		,dbo.fn_Trim([ＳＤＰメーカーコード])
		,dbo.fn_ZTrim([備考])
		,dbo.fn_Trim([代表JANメーカーコード])
		,dbo.fn_Trim([ＥＤＩメーカーコード])
		,dbo.fn_Trim([自社区分])
		,dbo.fn_ZTrim([メーカー特徴])
		,dbo.fn_Trim([プログラムID])
		,dbo.fn_Trim([入力担当者ID])
		,dbo.fn_Trim([入力端末ID])
		,dbo.fn_Trim([作成日])
		,dbo.fn_Trim([更新日])
		,dbo.fn_Trim([マシン日付])
		,dbo.fn_Trim([マシン時刻])
		,dbo.fn_Trim([削除フラグ])
		,@varUserId
		,@varUpdateDate
	FROM [WUM_Kメーカーマスタ]
--	WHERE NOT EXISTS (
--		SELECT 'X' FROM [UM_Kメーカーマスタ]
--		WHERE [UM_Kメーカーマスタ].[仕入先CD] = @varShiiresakiCd
--		  AND [UM_Kメーカーマスタ].[メーカーコード] = dbo.fn_Trim([WUM_Kメーカーマスタ].[メーカーコード])
--	)
	
	IF @@error <> 0 GOTO Error_RollBack
	
	---------------------------------------------------------
	-- MNT_DFSﾒｰｶｰ
	---------------------------------------------------------
	-- 削除処理
	TRUNCATE TABLE [MNT_DFSﾒｰｶｰ]
	
	IF @@error <> 0 GOTO Error_RollBack
	
	-- 登録処理
	INSERT INTO [MNT_DFSﾒｰｶｰ]
		([JANﾒｰｶｰｺｰﾄﾞ]
		,[ﾒｰｶｰ正式名称]
		,[ﾒｰｶｰ正式ｶﾅ名称]
		,[ﾒｰｶｰ名_検索用]
		,[代表JANﾒｰｶｰｺｰﾄﾞ]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		[ＪＡＮメーカーコード] AS JANﾒｰｶｰｺｰﾄﾞ
		,[メーカー漢字名称] AS ﾒｰｶｰ正式名称
		,[メーカー名カナ] AS ﾒｰｶｰ正式ｶﾅ名称
		,[メーカー名_検索用] AS ﾒｰｶｰ名_検索用
		,[代表JANメーカーコード] AS [代表JANﾒｰｶｰｺｰﾄﾞ]
		,@varUserId
		,@varUpdateDate
	FROM (
		SELECT
			 TMP.ＪＡＮメーカーコード
			,UM_Kメーカーマスタ.メーカー漢字名称
			,UM_Kメーカーマスタ.メーカー名カナ
			,UM_Kメーカーマスタ.メーカー名_検索用
			,UM_Kメーカーマスタ.代表JANメーカーコード
			,RANK() OVER (PARTITION BY TMP.ＪＡＮメーカーコード ORDER BY 商品数 DESC,TMP.メーカーコード) AS ランク
		FROM (
			SELECT 仕入先CD,ＪＡＮメーカーコード,メーカーコード,COUNT(JIコード) AS 商品数
			FROM UM_K商品マスタ基本属性部
			WHERE 仕入先CD = @varShiiresakiCd
			  AND ＪＡＮメーカーコード <> ''
			GROUP BY 仕入先CD,ＪＡＮメーカーコード,メーカーコード
		) AS TMP
		LEFT JOIN UM_Kメーカーマスタ
		  ON UM_Kメーカーマスタ.仕入先CD = TMP.仕入先CD
		 AND UM_Kメーカーマスタ.メーカーコード = TMP.メーカーコード
	) AS TMP
	WHERE
		TMP.ランク = 1
		
	IF @@error <> 0 GOTO Error_RollBack
	
	RETURN 0

/* エラー時処理 */
Error_RollBack:
	RETURN 99

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
