if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PM_半製品レシピ更新抽出]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PM_レシピ関連食材設定変更]
GO


SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE PROCEDURE PM_レシピ関連食材設定変更
    @strSessionID varchar(20)  /* セッションID */
    , @numKigyoCd numeric(8,0) /* 企業CD */
    , @numTenpoCd numeric(4,0) /* 店舗CD */
    , @strKigyoFoodCd varchar(13)  /* 企業食材CD */
    , @numHanseihinKubun numeric(1,0) /* 半製品区分(0:食材 1:半製品) */
    , @strMstChgDateTime varchar(19)  /* マスタ変更日時(yyyy/mm/dd hh:nn:ss) */
    , @numChgKubun numeric(1,0) /* 変更区分(0:食材マスタ 1:レシピ) */
WITH RECOMPILE
AS
/*⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔
//  関数名      : PM_レシピ関連食材設定変更
//  機能概要    : 半製品レシピ更新対象を抽出して更新日を一時テーブルに保存する
//  引数        : @strSessionID      : セッションID
//              : @numKigyoCd        : 企業CD
//              : @numTenpoCd        : 店舗CD（企業単位の場合⇒0）
//              : @strKigyoFoodCd    : 企業食材CD
//              : @numHanseihinKubun : 半製品区分(0:食材 1:半製品)
//              : @strMstChgDateTime : マスタ変更日時
//              : @numChgKubun       : 変更区分（0:食材マスタ 1:レシピ）
//  戻り値      : 0:正常終了 0以外:エラー終了
//  備考        : 
//  更新履歴    : 2013/06/03 新規作成 by 鈴木
//              : 2014/10/03 WITH RECOMPILE句を追加 by 鈴木
//⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔⇔*/

SET NoCount ON

/*------------------*/
/*       定義       */
/*------------------*/

DECLARE @numIndex numeric(1,0)
DECLARE @intError int


IF @numHanseihinKubun = 1
	/* 半製品の場合のみ以下の処理を実行 */
	BEGIN
		
		/*******************************************************
		  ワークテーブルの削除を行う
		 *******************************************************/
		DELETE
		  FROM WM_半製品レシピ更新対象
		 WHERE SESSIONID = @strSessionID
		   AND 作成日時 = @strMstChgDateTime
		--エラーチェック
		SET @intError = @@error
		IF @intError <> 0 GOTO Error_Proc
		
		
		/*******************************************************
		  処理対象半製品の情報をワークテーブルに登録
		 *******************************************************/
		INSERT INTO WM_半製品レシピ更新対象 (
		       SESSIONID
		     , 作成日時
		     , 企業CD
		     , 店舗CD
		     , 半製品企業食材CD
		     , 階層ID
		) VALUES (
		       @strSessionID
		     , @strMstChgDateTime
		     , @numKigyoCd
		     , @numTenpoCd
		     , @strKigyoFoodCd
		     , 1
		)
		--エラーチェック
		SET @intError = @@error
		IF @intError <> 0 GOTO Error_Proc
		
		/*
		食材マスタ変更の場合、対象半製品に店舗レシピが存在する場合は
		その店舗CD分のワークも登録する
		*/
		IF @numChgKubun = 0
		BEGIN
		    INSERT INTO WM_半製品レシピ更新対象 (
		           SESSIONID
		         , 作成日時
		         , 企業CD
		         , 店舗CD
		         , 半製品企業食材CD
		         , 階層ID)
		    SELECT DISTINCT @strSessionID
		         , @strMstChgDateTime
		         , 企業CD
		         , 店舗CD
		         , ﾒﾆｭｰCD
		         , 1
		      FROM M_店舗ﾚｼﾋﾟ
		     WHERE 企業CD = @numKigyoCd
		       AND ﾒﾆｭｰCD = @strKigyoFoodCd
		       AND ﾒﾆｭｰ区分 = 1
		    --エラーチェック
		    SET @intError = @@error
		    IF @intError <> 0 GOTO Error_Proc
		END
		
		
		/*******************************************************
		  ワークの半製品をレシピに含む半製品を抽出（２階層行う）
		 *******************************************************/
		SET @numIndex = 1
		WHILE @numIndex <= 2
			BEGIN
			    
			    --登録処理実行
			    INSERT INTO WM_半製品レシピ更新対象
			         ( SESSIONID
			         , 作成日時
			         , 企業CD
			         , 店舗CD
			         , 半製品企業食材CD
			         , 階層ID) 
			    SELECT @strSessionID
			         , @strMstChgDateTime
			         , WK_レシピ変更半製品.企業CD
			         , WK_レシピ変更半製品.店舗CD
			         , WK_レシピ変更半製品.半製品企業食材CD
			         , @numIndex + 1
			      FROM (--▽▽▽ 企業単位レシピ分 ▽▽▽
			            SELECT DISTINCT 企業CD
			                 , 0 AS 店舗CD
			                 , ﾒﾆｭｰCD AS 半製品企業食材CD
			              FROM M_ﾚｼﾋﾟ
			             WHERE EXISTS
			                   (SELECT 'X'
			                      FROM WM_半製品レシピ更新対象 WM_TBL
			                     WHERE WM_TBL.SESSIONID = @strSessionID
			                       AND WM_TBL.作成日時  = @strMstChgDateTime
			                       AND WM_TBL.企業CD = M_ﾚｼﾋﾟ.企業CD
			                       AND WM_TBL.半製品企業食材CD = M_ﾚｼﾋﾟ.食材CD
			                       AND WM_TBL.階層ID = @numIndex
			                       AND M_ﾚｼﾋﾟ.ﾒﾆｭｰ区分 = 1
			                   )
			             UNION 
			            --▽▽▽ 店舗単位レシピ分 ▽▽▽
			            SELECT DISTINCT 企業CD
			                 , 店舗CD
			                 , ﾒﾆｭｰCD AS 半製品企業食材CD
			              FROM M_店舗ﾚｼﾋﾟ
			             WHERE EXISTS
			                   (SELECT 'X'
			                      FROM WM_半製品レシピ更新対象 WM_TBL
			                     WHERE WM_TBL.SESSIONID = @strSessionID
			                       AND WM_TBL.作成日時  = @strMstChgDateTime
			                       AND WM_TBL.企業CD = M_店舗ﾚｼﾋﾟ.企業CD
			                       AND CASE WHEN WM_TBL.店舗CD <> 0 THEN WM_TBL.店舗CD ELSE M_店舗ﾚｼﾋﾟ.店舗CD END = M_店舗ﾚｼﾋﾟ.店舗CD
			                       AND WM_TBL.半製品企業食材CD = M_店舗ﾚｼﾋﾟ.食材CD
			                       AND WM_TBL.階層ID = @numIndex
			                       AND M_店舗ﾚｼﾋﾟ.ﾒﾆｭｰ区分 = 1
			                   )
			           ) WK_レシピ変更半製品
			     WHERE NOT EXISTS
			           (SELECT 'X'
			              FROM WM_半製品レシピ更新対象 WK_登録済み
			             WHERE WK_登録済み.SESSIONID = @strSessionID
			               AND WK_登録済み.作成日時 = @strMstChgDateTime
			               AND WK_レシピ変更半製品.企業CD = WK_登録済み.企業CD
			               AND WK_レシピ変更半製品.店舗CD = WK_登録済み.店舗CD
			               AND WK_レシピ変更半製品.半製品企業食材CD = WK_登録済み.半製品企業食材CD
			           )
			    --エラーチェック
			    SET @intError = @@error
			    IF @intError <> 0 GOTO Error_Proc
			    
			    --インデクスをカウントアップ
			    SET @numIndex = @numIndex + 1
			END
		
		
		/*******************************************************
		  ワークテーブルのデータを一時テーブルに保存
		 *******************************************************/
		/* 一時テーブルの不要データを削除(前回更新で店舗レシピマスタが削除された分) */
		DELETE
		  FROM TMP_半製品レシピ更新日時
		 WHERE EXISTS
		       (SELECT 'X'
		          FROM WM_半製品レシピ更新対象 WM_TBL
		         WHERE WM_TBL.SESSIONID = @strSessionID
		           AND WM_TBL.作成日時 = @strMstChgDateTime
		           AND WM_TBL.企業CD = TMP_半製品レシピ更新日時.企業CD
		           AND WM_TBL.店舗CD = 0
		           AND WM_TBL.半製品企業食材CD = TMP_半製品レシピ更新日時.半製品企業食材CD
		       )
		   AND NOT EXISTS
		       (SELECT 'X'
		          FROM M_店舗ﾚｼﾋﾟ
		         WHERE M_店舗ﾚｼﾋﾟ.企業CD = TMP_半製品レシピ更新日時.企業CD
		           AND M_店舗ﾚｼﾋﾟ.店舗CD = TMP_半製品レシピ更新日時.店舗CD
		           AND M_店舗ﾚｼﾋﾟ.ﾒﾆｭｰCD = TMP_半製品レシピ更新日時.半製品企業食材CD
		           AND M_店舗ﾚｼﾋﾟ.ﾒﾆｭｰ区分 = 1
		       )
		--エラーチェック
		SET @intError = @@error
		IF @intError <> 0 GOTO Error_Proc

		/* 一時テーブルのデータ更新 */
		UPDATE TMP_半製品レシピ更新日時
		   SET マスタ更新日時 = @strMstChgDateTime
		 WHERE EXISTS
		       (SELECT 'X'
		          FROM WM_半製品レシピ更新対象 WM_TBL
		         WHERE WM_TBL.SESSIONID = @strSessionID
		           AND WM_TBL.作成日時 = @strMstChgDateTime
		           AND WM_TBL.企業CD = TMP_半製品レシピ更新日時.企業CD
		           AND WM_TBL.店舗CD = TMP_半製品レシピ更新日時.店舗CD
		           AND WM_TBL.半製品企業食材CD = TMP_半製品レシピ更新日時.半製品企業食材CD
		       )
		--エラーチェック
		SET @intError = @@error
		IF @intError <> 0 GOTO Error_Proc

		/* 一時テーブルのデータ登録 */
		INSERT INTO TMP_半製品レシピ更新日時 (
		       企業CD
		     , 店舗CD
		     , 半製品企業食材CD
		     , マスタ更新日時 ) 
		SELECT 企業CD
		     , 店舗CD
		     , 半製品企業食材CD
		     , @strMstChgDateTime
		  FROM WM_半製品レシピ更新対象 WM_TBL
		 WHERE SESSIONID = @strSessionID
		   AND 作成日時 = @strMstChgDateTime
		   AND NOT EXISTS
		       (SELECT 'X'
		          FROM TMP_半製品レシピ更新日時 TMP_TBL
		         WHERE WM_TBL.企業CD = TMP_TBL.企業CD
		           AND WM_TBL.店舗CD = TMP_TBL.店舗CD
		           AND WM_TBL.半製品企業食材CD = TMP_TBL.半製品企業食材CD
		       )
		--エラーチェック
		SET @intError = @@error
		IF @intError <> 0 GOTO Error_Proc
		
		
		/*******************************************************
		  レシピ展開一時データから
		  設定変更された半製品のレシピデータを削除
		 *******************************************************/
		DELETE
		  FROM TMP_レシピ展開_半製品
		 WHERE 企業CD = @numKigyoCd
		   AND 店舗CD = CASE WHEN @numTenpoCd <> 0 THEN @numTenpoCd ELSE 店舗CD END
		   AND 半製品企業食材CD = @strKigyoFoodCd
		--エラーチェック
		SET @intError = @@error
		IF @intError <> 0 GOTO Error_Proc
		
	END



/*******************************************************
  レシピ展開データから
  設定変更された食材をレシピに含むデータを削除
 *******************************************************/
/* 半製品レシピ */
DELETE
  FROM TMP_レシピ展開_半製品
 WHERE EXISTS
       (SELECT 'X'
          FROM (SELECT 企業CD, 店舗CD, 半製品企業食材CD
                  FROM TMP_レシピ展開_半製品
                 WHERE 企業CD = @numKigyoCd
                   AND 店舗CD = CASE WHEN @numTenpoCd <> 0 THEN @numTenpoCd ELSE 店舗CD END
                   AND 企業食材CD =  @strKigyoFoodCd
               ) WK_削除対象
         WHERE WK_削除対象.企業CD = TMP_レシピ展開_半製品.企業CD
           AND WK_削除対象.店舗CD = TMP_レシピ展開_半製品.店舗CD
           AND WK_削除対象.半製品企業食材CD = TMP_レシピ展開_半製品.半製品企業食材CD
       )
--エラーチェック
SET @intError = @@error
IF @intError <> 0 GOTO Error_Proc

/* メニューレシピ */
DELETE
  FROM TMP_レシピ展開_メニュー
 WHERE EXISTS
       (SELECT 'X'
          FROM (SELECT 企業CD, 店舗CD, メニューCD
                  FROM TMP_レシピ展開_メニュー
                 WHERE 企業CD = @numKigyoCd
                   AND 店舗CD = CASE WHEN @numTenpoCd <> 0 THEN @numTenpoCd ELSE 店舗CD END
                   AND 企業食材CD =  @strKigyoFoodCd
               ) WK_削除対象
         WHERE WK_削除対象.企業CD = TMP_レシピ展開_メニュー.企業CD
           AND WK_削除対象.店舗CD = TMP_レシピ展開_メニュー.店舗CD
           AND WK_削除対象.メニューCD = TMP_レシピ展開_メニュー.メニューCD
       )
--エラーチェック
SET @intError = @@error
IF @intError <> 0 GOTO Error_Proc



/*------------------*/
/*     正常終了     */
/*------------------*/
RETURN 0



/*------------------*/
/*     異常終了     */
/*------------------*/
Error_Proc:
RETURN @intError

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

