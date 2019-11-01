SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_配送店舗設定更新
GO


CREATE  TRIGGER TR_配送店舗設定更新
ON 	M_配送店舗設定
FOR UPDATE,DELETE,INSERT
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_配送店舗設定更新
■	機能概要	:	[M_配送店舗設定]変更時処理
■	備考		:
■	更新履歴	: 	Rev 17.9.19 No.17_052 食材マスタの中間テーブル構築(s-768) 新規作成 by 吉村み
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo			int
DECLARE @delKigyo		int
DECLARE @varSysDate		varchar(19)	/* ｼｽﾃﾑ日付 */
DECLARE @varUserID		varchar(8)	/* ﾕｰｻﾞID */
DECLARE @varUpdateDate	varchar(19)	/* 更新日付 */
DECLARE @UpdateFlg		int			/* 更新ﾌﾗｸﾞ(中間テーブルに影響がある項目が更新されたか判断するﾌﾗｸﾞ) */


/*=================================================
	食材検索時の中間テーブル生成フラグを立てる
=================================================*/

	SET @Kigyo = NULL
	SET @delKigyo = NULL	
	SET @varUserID = NULL
	SET @varUpdateDate = NULL
	SET @UpdateFlg = NULL
	SET @varSysDate = REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')	/* SYSTEM日付取得 */

	SELECT @Kigyo = 企業CD, @varUserID = ﾕｰｻﾞID, @varUpdateDate = 更新日付 FROM INSERTED
	SELECT @delKigyo = 企業CD FROM DELETED

	/* 中間テーブルに影響がある項目が更新されたか判断 */
	IF  @Kigyo IS NOT NULL AND @delKigyo IS NOT NULL
	BEGIN
        SELECT
          @UpdateFlg = INSERTED.企業CD 
        FROM
          DELETED
          , INSERTED 
        WHERE
		  DELETED.企業CD <> INSERTED.企業CD 
		  OR DELETED.店舗CD <> INSERTED.店舗CD
		  OR DELETED.配送部門CD <> INSERTED.配送部門CD
	END

    UPDATE M_食材中間テーブル生成管理 
    SET
      生成ﾌﾗｸﾞ = 1
      , ﾕｰｻﾞID = ISNULL(@varUserID, 'TRIGGER')
      , 更新日付 = ISNULL(@varUpdateDate, @varSysDate) 
    FROM
      ( 
	    /* [M_配送店舗設定]削除時 または [M_配送店舗設定]更新時 */
        SELECT
          DELETED.企業CD
          , DELETED.店舗CD 
        FROM
          DELETED 
        WHERE
          (@Kigyo IS NULL AND @delKigyo IS NOT NULL) 
          OR (@UpdateFlg IS NOT NULL)
        UNION 
		/* [M_配送店舗設定]登録時 または [M_配送店舗設定]更新時 */
        SELECT
          INSERTED.企業CD
          , INSERTED.店舗CD 
        FROM
          INSERTED 
        WHERE
          (@Kigyo IS NOT NULL AND @delKigyo IS NULL) 
          OR (@UpdateFlg IS NOT NULL) 
      ) WK 
    WHERE
      WK.企業CD = M_食材中間テーブル生成管理.企業CD 
      AND WK.店舗CD = M_食材中間テーブル生成管理.店舗CD

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
