if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PWUM_K量販店マスタ]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PWUM_K量販店マスタ]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE PWUM_K量販店マスタ
	 @varProcessId varchar(10)			/* プロセスID */
	,@varCreateDate varchar(19)			/* 作成日時 */
	,@varShiiresakiCd numeric(8,0)		/* 仕入先CD */
	,@varSplitFileName varchar(10)		/* 分割ファイル名 */
AS
BEGIN

/************************************************************************
 *	オブジェクト: ストアドプロシージャ
 *	関数名		: dbo.PWUM_K量販店マスタ
 *	機能概要	: WUM_K量販店マスタ用のﾌﾟﾛｼｰｼﾞｬ
 *	引数		: varProcessId		: プロセスID
 *				: varCreateDate		: 作成日時
 *				: varShiiresakiCd	: 仕入先CD
 *				: varSplitFileName	: 分割ファイル名
 *	戻値		: なし
 *	備考		: ストアド内でのトランザクションは行わない（ストアド自体の時間切れ対策）
 *	更新履歴	: Rev 12.11.21 新規作成 by 山村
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
	-- UM_K量販店マスタ
	---------------------------------------------------------
	-- 削除処理（登録対象グループコードに所属する全ての会計単位）
	DELETE
	  FROM UM_K量販店マスタ
	 WHERE 仕入先CD = @varShiiresakiCd
	   AND EXISTS
	       (SELECT 'X'
	          FROM MNT_連携ファイル名グループコード関連
	          LEFT JOIN
	               UM_K会計単位マスタ
	            ON UM_K会計単位マスタ.仕入先CD = @varShiiresakiCd
	           AND UM_K会計単位マスタ.グループコード = MNT_連携ファイル名グループコード関連.グループコード
	         WHERE MNT_連携ファイル名グループコード関連.連携ファイル名 = @varSplitFileName
	           AND UM_K会計単位マスタ.会計単位 = UM_K量販店マスタ.会計単位
	       )
	
	IF @@error <> 0 GOTO Error_RollBack
	
	
	-- 削除処理（会計単位マスタが存在しないデータ）
	DELETE
	  FROM UM_K量販店マスタ
	 WHERE 仕入先CD = @varShiiresakiCd
	   AND NOT EXISTS
	       (SELECT 'X'
	          FROM UM_K会計単位マスタ
	         WHERE UM_K会計単位マスタ.仕入先CD = @varShiiresakiCd
	           AND UM_K会計単位マスタ.会計単位 = UM_K量販店マスタ.会計単位
	       )
	
	IF @@error <> 0 GOTO Error_RollBack
	
	
	-- 登録処理
	INSERT INTO [UM_K量販店マスタ]
		([仕入先CD]
		,[量販店コード]
		,[会計単位]
		,[量販店名称漢字]
		,[量販店名称伝票用]
		,[量販店名称カナ]
		,[量販店商品コード桁数]
		,[アプローチ量販店コード]
		,[業界統一量販店コード]
		,[プログラムID]
		,[入力担当者ID]
		,[入力端末ID]
		,[作成日]
		,[更新日]
		,[マシン日付]
		,[マシン時刻]
		,[削除フラグ]
		,[排他制御情報]
		,[予備フラグ１]
		,[予備フラグ２]
		,[予備フラグ３]
		,[新　量販店税区分]
		,[新　量販店税区分適用開始日]
		,[旧　量販店税区分]
		,[旧　量販店税区分適用開始日]
		,[予備エリア]
		,[ﾕｰｻﾞID]
		,[更新日付])
	SELECT
		 @varShiiresakiCd
		,dbo.fn_Trim([量販店コード])
		,dbo.fn_Trim([会計単位])
		,dbo.fn_Trim([量販店名称漢字])
		,dbo.fn_Trim([量販店名称伝票用])
		,dbo.fn_Trim([量販店名称カナ])
		,dbo.fn_Trim([量販店商品コード桁数])
		,dbo.fn_Trim([アプローチ量販店コード])
		,dbo.fn_Trim([業界統一量販店コード])
		,dbo.fn_Trim([プログラムID])
		,dbo.fn_Trim([入力担当者ID])
		,dbo.fn_Trim([入力端末ID])
		,dbo.fn_Trim([作成日])
		,dbo.fn_Trim([更新日])
		,dbo.fn_Trim([マシン日付])
		,dbo.fn_Trim([マシン時刻])
		,dbo.fn_Trim([削除フラグ])
		,dbo.fn_Trim([排他制御情報])
		,dbo.fn_Trim([予備フラグ１])
		,dbo.fn_Trim([予備フラグ２])
		,dbo.fn_Trim([予備フラグ３])
		,dbo.fn_Trim([新　量販店税区分])
		,dbo.fn_Trim([新　量販店税区分適用開始日])
		,dbo.fn_Trim([旧　量販店税区分])
		,dbo.fn_Trim([旧　量販店税区分適用開始日])
		,dbo.fn_Trim([予備エリア])
		,@varUserId
		,@varUpdateDate
	FROM [WUM_K量販店マスタ]
	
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
