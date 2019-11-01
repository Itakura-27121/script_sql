if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PJ_W_DL_TMP_入出荷予定伝票HF作成1_テーブル最適化]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PJ_W_DL_TMP_入出荷予定伝票HF作成1_テーブル最適化]
GO

SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE  PROCEDURE PJ_W_DL_TMP_入出荷予定伝票HF作成1_テーブル最適化

AS
BEGIN
/************************************************************************
 *  オブジェクト: [PJ_W_DL_TMP_入出荷予定伝票HF作成1_テーブル最適化]
 *  機能概要    : プロシージャ[PJ_W_DL_TMP_入出荷予定伝票HF作成1] に関わるテーブルを最適化する。
 *  引数        : 無し
 *  戻り値      : 正常終了：0  異常終了：-1
 *  備考        : 以下のテーブルを最適化する。
 *				:　・TMP_入出荷予定伝票HF
 *				:　・TMP_入出荷予定伝票ｻﾌﾞHF
 *				:　・TMP_入出荷予定伝票_即受追加HF
 *				:　・TMP_入出荷予定伝票_即受追加ｻﾌﾞHF
 *  更新履歴    : Rev 19.10.29 No.19_027 発注締処理異常終了時の再処理(s-803) 新規作成 by 川村
 ************************************************************************/
    
    
	-- ■指定インデックスのロックなし最適化(再構築)実行
	ALTER INDEX [PK_TMP_入出荷予定伝票HF]				ON TMP_入出荷予定伝票HF				REBUILD WITH (ONLINE = ON)
	ALTER INDEX [PK_TMP_入出荷予定伝票ｻﾌﾞHF]			ON TMP_入出荷予定伝票ｻﾌﾞHF			REBUILD WITH (ONLINE = ON)
	ALTER INDEX [PK_TMP_入出荷予定伝票_即受追加HF]		ON TMP_入出荷予定伝票_即受追加HF	REBUILD WITH (ONLINE = ON)
	ALTER INDEX [PK_TMP_入出荷予定伝票_即受追加ｻﾌﾞHF]	ON TMP_入出荷予定伝票_即受追加ｻﾌﾞHF	REBUILD WITH (ONLINE = ON)

	-- ◆統計情報の更新
	UPDATE STATISTICS TMP_入出荷予定伝票HF				[PK_TMP_入出荷予定伝票HF]			  WITH FULLSCAN
	UPDATE STATISTICS TMP_入出荷予定伝票ｻﾌﾞHF			[PK_TMP_入出荷予定伝票ｻﾌﾞHF]		  WITH FULLSCAN
	UPDATE STATISTICS TMP_入出荷予定伝票_即受追加HF		[PK_TMP_入出荷予定伝票_即受追加HF]	  WITH FULLSCAN
	UPDATE STATISTICS TMP_入出荷予定伝票_即受追加ｻﾌﾞHF  [PK_TMP_入出荷予定伝票_即受追加ｻﾌﾞHF] WITH FULLSCAN
    
    IF @@error = 0
    BEGIN
        RETURN 0
    END
    ELSE
    BEGIN
        RETURN -1
    END

END

GO
SET QUOTED_IDENTIFIER OFF
GO
SET ANSI_NULLS ON
GO
