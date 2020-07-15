if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_K商品部門マスタ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_K商品部門マスタ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PWUM_K商品部門マスタ
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
	,@varSplitFileName varchar(10)		/* 分割ファイル名 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_K商品部門マスタ
 *	機能概要	: WUM_K商品部門マスタ用のﾌﾟﾛｼｰｼﾞｬ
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
	-- UM_K商品部門マスタ
	---------------------------------------------------------
	-- 削除処理（登録対象グループコードに所属する全ての会計単位）
	DELETE
	  FROM UM_K商品部門マスタ
	 WHERE 仕入先CD = @varShiiresakiCd
	   AND EXISTS
	       (SELECT 'X'
	          FROM MNT_連携ファイル名グループコード関連
	          LEFT JOIN
	               UM_K会計単位マスタ
	            ON UM_K会計単位マスタ.仕入先CD = @varShiiresakiCd
	           AND UM_K会計単位マスタ.グループコード = MNT_連携ファイル名グループコード関連.グループコード
	         WHERE MNT_連携ファイル名グループコード関連.連携ファイル名 = @varSplitFileName
	           AND UM_K会計単位マスタ.会計単位 = UM_K商品部門マスタ.会計単位
	       )
	
	IF @@error <> 0 GOTO Error_RollBack
	
	
	-- 削除処理（会計単位マスタが存在しないデータ）
	DELETE
	  FROM UM_K商品部門マスタ
	 WHERE 仕入先CD = @varShiiresakiCd
	   AND NOT EXISTS
	       (SELECT 'X'
	          FROM UM_K会計単位マスタ
	         WHERE UM_K会計単位マスタ.仕入先CD = @varShiiresakiCd
	           AND UM_K会計単位マスタ.会計単位 = UM_K商品部門マスタ.会計単位
	       )
	
	IF @@error <> 0 GOTO Error_RollBack
	
	
	-- 登録処理
	INSERT INTO [UM_K商品部門マスタ]
		([仕入先CD]
		,[会計単位]
		,[商品部門]
		,[商品部門漢字]
		,[商品部門漢字略称]
		,[商品部門カナ]
		,[商品部門カナ略称]
		,[新_BU間決済サイト]
		,[旧_BU間決済サイト]
		,[新BU間決済サイト適用開始日]
		,[商品大部門]
		,[商品大部門名称]
		,[予備エリア１]
		,[予備エリア２]
		,[予備エリア３]
		,[予備エリア４]
		,[予備エリア５]
		,[共通レコード登録日]
		,[共通レコード登録時刻]
		,[共通レコード更新日]
		,[共通レコード更新時刻]
		,[共通レコード更新ユーザID]
		,[共通レコード更新プログラムID]
		,[共通レコード更新端末ID]
		,[共通レコード削除フラグ]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		 @varShiiresakiCd
		,dbo.fn_Trim([会計単位])
		,dbo.fn_Trim([商品部門])
		,dbo.fn_ZTrim([商品部門漢字])
		,dbo.fn_ZTrim([商品部門漢字略称])
		,dbo.fn_Trim([商品部門カナ])
		,dbo.fn_Trim([商品部門カナ略称])
		,[新_BU間決済サイト]
		,[旧_BU間決済サイト]
		,dbo.fn_Trim([新BU間決済サイト適用開始日])
		,dbo.fn_Trim([商品大部門])
		,dbo.fn_ZTrim([商品大部門名称])
		,dbo.fn_Trim([予備エリア１])
		,dbo.fn_Trim([予備エリア２])
		,dbo.fn_Trim([予備エリア３])
		,dbo.fn_Trim([予備エリア４])
		,dbo.fn_Trim([予備エリア５])
		,dbo.fn_Trim([共通レコード登録日])
		,dbo.fn_Trim([共通レコード登録時刻])
		,dbo.fn_Trim([共通レコード更新日])
		,dbo.fn_Trim([共通レコード更新時刻])
		,dbo.fn_Trim([共通レコード更新ユーザID])
		,dbo.fn_Trim([共通レコード更新プログラムID])
		,dbo.fn_Trim([共通レコード更新端末ID])
		,dbo.fn_Trim([共通レコード削除フラグ])
		,@varUserId
		,@varUpdateDate
	FROM [WUM_K商品部門マスタ]
	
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
