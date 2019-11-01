SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_仕入先追加配送ﾊﾟﾀｰﾝ更新
GO


CREATE  TRIGGER TR_仕入先追加配送ﾊﾟﾀｰﾝ更新
ON 	M_仕入先追加配送ﾊﾟﾀｰﾝ
FOR UPDATE,DELETE,INSERT
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_仕入先追加配送ﾊﾟﾀｰﾝ更新
■	機能概要	:	[M_仕入先追加配送ﾊﾟﾀｰﾝ]変更時処理
■	備考		:
■	更新履歴	: 	Rev 17.9.19 No.17_052 食材マスタの中間テーブル構築(s-768) 新規作成 by 吉村み
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @ShokuzaiID			int
DECLARE @delShokuzaiID		int
DECLARE @UpdateFlg			int	/* 更新ﾌﾗｸﾞ(中間テーブルに影響がある項目が更新されたか判断するﾌﾗｸﾞ) */


/*=======================================================================
	食材検索時の中間テーブル[TMP_食材_仕入先配送パターン]を生成する
=======================================================================*/

	SET @ShokuzaiID = NULL
	SET @delShokuzaiID = NULL
	SET @UpdateFlg = NULL

	SELECT @ShokuzaiID = 食材ID FROM INSERTED
	SELECT @delShokuzaiID = 食材ID FROM DELETED

	/* 中間テーブルに影響がある項目が更新されたか判断 */
	IF @ShokuzaiID IS NOT NULL AND @delShokuzaiID IS NOT NULL
	BEGIN
        SELECT
          @UpdateFlg = INSERTED.食材ID 
        FROM
          DELETED
          , INSERTED 
        WHERE
		  DELETED.食材ID <> INSERTED.食材ID
		  OR DELETED.配送ﾊﾟﾀｰﾝCD <> INSERTED.配送ﾊﾟﾀｰﾝCD 
	END

	/* [M_仕入先追加配送ﾊﾟﾀｰﾝ]削除時 または [M_仕入先追加配送ﾊﾟﾀｰﾝ]更新時 */
	IF (@ShokuzaiID IS NULL AND @delShokuzaiID IS NOT NULL) OR @UpdateFlg IS NOT NULL
	BEGIN
		DELETE 
		FROM
		  TMP_食材_仕入先配送パターン 
		FROM
		  DELETED 
		WHERE
		  DELETED.食材ID = TMP_食材_仕入先配送パターン.食材ID 
		  AND DELETED.配送ﾊﾟﾀｰﾝCD = TMP_食材_仕入先配送パターン.配送ﾊﾟﾀｰﾝCD 
		  AND NOT EXISTS ( 
		    SELECT
		      * 
		    FROM
		      M_業者企業食材 WITH(NOLOCK)
		    WHERE
		      M_業者企業食材.食材ID = DELETED.食材ID 
		      AND M_業者企業食材.配送ﾊﾟﾀｰﾝCD = DELETED.配送ﾊﾟﾀｰﾝCD
		  ) 
	END

	/* [M_仕入先追加配送ﾊﾟﾀｰﾝ]登録時 または [M_仕入先追加配送ﾊﾟﾀｰﾝ]更新時 */
	IF (@ShokuzaiID IS NOT NULL AND @delShokuzaiID IS NULL) OR @UpdateFlg IS NOT NULL
	BEGIN
        INSERT INTO TMP_食材_仕入先配送パターン(
          食材ID
          , 配送ﾊﾟﾀｰﾝCD
        ) 
        SELECT
          INSERTED.食材ID
          , INSERTED.配送ﾊﾟﾀｰﾝCD
        FROM
          INSERTED 
	END

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
