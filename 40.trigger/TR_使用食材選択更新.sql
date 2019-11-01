SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_使用食材選択更新
GO


CREATE  TRIGGER TR_使用食材選択更新
ON 	M_使用食材選択
FOR UPDATE,DELETE,INSERT
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_使用食材選択更新
■	機能概要	:	M_使用食材選択変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	2007/04/13 	新規作成 by 山村
■				: 	Rev 17.9.19 No.17_052 食材マスタの中間テーブル構築(s-768) by 吉村み
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo			int
DECLARE @delKigyo		int
DECLARE @varSysDate		varchar(19)	/* ｼｽﾃﾑ日付 */
DECLARE @varUserID		varchar(8)	/* ﾕｰｻﾞID */
DECLARE @varUpdateDate	varchar(19)	/* 更新日付 */
DECLARE @UpdateFlg		int			/* 更新ﾌﾗｸﾞ(中間テーブルに影響がある項目が更新されたか判断するﾌﾗｸﾞ) */


	/* DELETEDテーブルからデータ取得 */
	INSERT INTO M_履歴_使用食材選択
		(企業CD,KeyCD,区分,企業食材CD,ﾕｰｻﾞID,更新日付)	
	SELECT 企業CD,KeyCd,区分,企業食材CD,ﾕｰｻﾞID,更新日付 
	FROM DELETED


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
		  OR DELETED.KeyCD <> INSERTED.KeyCD
		  OR DELETED.区分 <> INSERTED.区分
		  OR DELETED.企業食材CD <> INSERTED.企業食材CD 
	END

	UPDATE M_食材中間テーブル生成管理 
	SET
	  生成ﾌﾗｸﾞ = 1
	  , ﾕｰｻﾞID = ISNULL(@varUserID, 'TRIGGER')
	  , 更新日付 = ISNULL(@varUpdateDate, @varSysDate) 
	FROM
	  ( 
	    /* [M_使用食材選択]削除時 または [M_使用食材選択]更新時 */
	    SELECT
	      DELETED.企業CD
	      , M_店舗.店舗CD 
	    FROM
	      DELETED 
	      INNER JOIN M_店舗 WITH (NOLOCK) 
	        ON DELETED.企業CD = M_店舗.企業CD 
	        AND DELETED.KeyCD = CASE WHEN DELETED.区分 = 0 THEN M_店舗.業態CD ELSE M_店舗.店舗CD END 
	    WHERE
	      (@Kigyo IS NULL AND @delKigyo IS NOT NULL) 
	      OR (@UpdateFlg IS NOT NULL) 
	    UNION 
		/* [M_使用食材選択]登録時 または [M_使用食材選択]更新時 */
	    SELECT
	      INSERTED.企業CD
	      , M_店舗.店舗CD 
	    FROM
	      INSERTED 
	      INNER JOIN M_店舗 WITH (NOLOCK)
	        ON INSERTED.企業CD = M_店舗.企業CD 
	        AND INSERTED.KeyCD = CASE WHEN INSERTED.区分 = 0 THEN M_店舗.業態CD ELSE M_店舗.店舗CD END 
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
