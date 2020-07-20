if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_K販売実績]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_K販売実績]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PWUM_K販売実績
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
	,@varSplitFileName varchar(10)		/* 分割ファイル名 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_K販売実績
 *	機能概要	: WUM_K販売実績用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varProcessId		: プロセスID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *				: varSplitFileName	: 分割ファイル名
 *	戻値		: なし
 *	備考		: 
 *	更新履歴	: Rev 11.9.9 新規作成 by 吉村
 *				: Rev 12.11.27 トランザクションをプロシージャの外へ by 吉村
 *              : Rev 20.7.14 No.148 商品情報検索機能の税率項目追加とデータ連携仕様改修（s-1064） by 鈴木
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
	-- UM_K販売実績
	---------------------------------------------------------
	-- 削除処理（登録対象グループコードに所属する全ての会計単位）
	DELETE
	  FROM UM_K販売実績
	 WHERE 仕入先CD = @varShiiresakiCd
	   AND EXISTS
	       (SELECT 'X'
	          FROM MNT_連携ファイル名グループコード関連
	          LEFT JOIN
	               UM_K会計単位マスタ
	            ON UM_K会計単位マスタ.仕入先CD = @varShiiresakiCd
	           AND UM_K会計単位マスタ.グループコード = MNT_連携ファイル名グループコード関連.グループコード
	         WHERE MNT_連携ファイル名グループコード関連.連携ファイル名 = @varSplitFileName
	           AND UM_K会計単位マスタ.会計単位 = UM_K販売実績.会計単位
	       )
	
	IF @@error <> 0 GOTO Error_RollBack
	
	-- 削除処理（会計単位マスタが存在しないデータ）
	DELETE
	  FROM UM_K販売実績
	 WHERE 仕入先CD = @varShiiresakiCd
	   AND NOT EXISTS
	       (SELECT 'X'
	          FROM UM_K会計単位マスタ
	         WHERE UM_K会計単位マスタ.仕入先CD = @varShiiresakiCd
	           AND UM_K会計単位マスタ.会計単位 = UM_K販売実績.会計単位
	       )
	
	IF @@error <> 0 GOTO Error_RollBack
	
	
	-- 登録処理
	INSERT INTO [UM_K販売実績]
		([仕入先CD]
		,[商流年月]
		,[会計単位]
		,[支社コード]
		,[商品コード]
		,[売上高]
		,[バラ数量]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		 @varShiiresakiCd
		,dbo.fn_Trim([商流年月])
		,dbo.fn_Trim([会計単位])
		,dbo.fn_Trim([支社コード])
		,dbo.fn_Trim([商品コード])
		,[売上高]
		,[バラ数量]
		,@varUserId
		,@varUpdateDate
	FROM [WUM_K販売実績]
	
	IF @@error <> 0 GOTO Error_RollBack
	
	---------------------------------------------------------
	-- UM_K販売実績出力期間
	---------------------------------------------------------
	-- 削除処理
	TRUNCATE TABLE [UM_K販売実績出力期間] 
	
	IF @@error <> 0 GOTO Error_RollBack
	
	-- 登録処理
	INSERT INTO [UM_K販売実績出力期間]
		([仕入先CD]
		,[商流年月]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT DISTINCT
		 [仕入先CD]
		,[商流年月]
		,@varUserId
		,@varUpdateDate
	FROM [UM_K販売実績]
	WHERE [UM_K販売実績].[仕入先CD] = @varShiiresakiCd

	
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
