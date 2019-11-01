SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_配送部門追加配送ﾊﾟﾀｰﾝ更新
GO


CREATE  TRIGGER TR_配送部門追加配送ﾊﾟﾀｰﾝ更新
ON 	M_配送部門追加配送ﾊﾟﾀｰﾝ
FOR UPDATE,DELETE,INSERT
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_配送部門追加配送ﾊﾟﾀｰﾝ更新
■	機能概要	:	[M_配送部門追加配送ﾊﾟﾀｰﾝ]変更時処理
■	備考		:
■	更新履歴	: 	Rev 17.9.19 No.17_052 食材マスタの中間テーブル構築(s-768) 新規作成 by 吉村み
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo			int
DECLARE @delKigyo		int
DECLARE @UpdateFlg		int	/* 更新ﾌﾗｸﾞ(中間テーブルに影響がある項目が更新されたか判断するﾌﾗｸﾞ) */


/*=======================================================================
	食材検索時の中間テーブル[TMP_食材_配送部門配送パターン]を生成する
=======================================================================*/

	SET @Kigyo = NULL
	SET @delKigyo = NULL
	SET @UpdateFlg = NULL

	SELECT @Kigyo = 企業CD FROM INSERTED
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
		  OR DELETED.企業食材CD <> INSERTED.企業食材CD
		  OR DELETED.配送ﾊﾟﾀｰﾝCD <> INSERTED.配送ﾊﾟﾀｰﾝCD
	END

	/* [M_配送部門追加配送ﾊﾟﾀｰﾝ]削除時 または [M_配送部門追加配送ﾊﾟﾀｰﾝ]更新時 */
	IF (@Kigyo IS NULL AND @delKigyo IS NOT NULL) OR @UpdateFlg IS NOT NULL
	BEGIN
		DELETE 
		FROM
		  TMP_食材_配送部門配送パターン 
		FROM
		  DELETED 
		WHERE
		  DELETED.企業CD = TMP_食材_配送部門配送パターン.企業CD 
		  AND DELETED.企業食材CD = TMP_食材_配送部門配送パターン.企業食材CD 
		  AND DELETED.配送ﾊﾟﾀｰﾝCD = TMP_食材_配送部門配送パターン.配送ﾊﾟﾀｰﾝCD
		  AND NOT EXISTS ( 
		    SELECT
		      * 
		    FROM
		      M_企業食材 WITH(NOLOCK)
		    WHERE
		      M_企業食材.企業CD = DELETED.企業CD 
		      AND M_企業食材.企業食材CD = DELETED.企業食材CD
			  AND M_企業食材.本部配送ﾊﾟﾀｰﾝCD = DELETED.配送ﾊﾟﾀｰﾝCD
		  ) 
	END

	/* [M_配送部門追加配送ﾊﾟﾀｰﾝ]登録時 または [M_配送部門追加配送ﾊﾟﾀｰﾝ]更新時 */
	IF (@Kigyo IS NOT NULL AND @delKigyo IS NULL) OR @UpdateFlg IS NOT NULL
	BEGIN
        INSERT INTO TMP_食材_配送部門配送パターン(
          企業CD
          , 企業食材CD
          , 配送ﾊﾟﾀｰﾝCD
          , 配送ﾊﾟﾀｰﾝ名称
        ) 
        SELECT
          INSERTED.企業CD
          , INSERTED.企業食材CD
          , INSERTED.配送ﾊﾟﾀｰﾝCD
          , M_配送ﾊﾟﾀｰﾝ.配送ﾊﾟﾀｰﾝ名称
        FROM
          INSERTED 
          LEFT JOIN M_配送ﾊﾟﾀｰﾝ WITH (NOLOCK) 
            ON M_配送ﾊﾟﾀｰﾝ.企業CD = INSERTED.企業CD 
            AND M_配送ﾊﾟﾀｰﾝ.配送ﾊﾟﾀｰﾝCD = INSERTED.配送ﾊﾟﾀｰﾝCD
	END

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
