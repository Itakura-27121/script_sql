SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_店舗仕入先選択更新
GO


CREATE  TRIGGER TR_店舗仕入先選択更新
ON 	M_店舗仕入先選択
FOR UPDATE,DELETE,INSERT
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_店舗仕入先選択更新
■	機能概要	:	M_店舗仕入先選択変更時の履歴保持対応
■	備考		:
■	更新履歴	: 	2007/04/16 	新規作成 by 山村
■				: 	Rev 17.9.19 No.17_052 食材マスタの中間テーブル構築(s-768) by 吉村み
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo			int
DECLARE @delKigyo		int
DECLARE @varSysDate		varchar(19)	/* ｼｽﾃﾑ日付 */
DECLARE @varUserID		varchar(8)	/* ﾕｰｻﾞID */
DECLARE @varUpdateDate	varchar(19)	/* 更新日付 */
DECLARE @UpdateFlg		int			/* 更新ﾌﾗｸﾞ(中間テーブルに影響がある項目が更新されたか判断するﾌﾗｸﾞ) */

	SET @Kigyo = Null
	
	SELECT @Kigyo = DELETED.企業CD 
		FROM DELETED LEFT JOIN INSERTED
		ON DELETED.企業CD = INSERTED.企業CD
		AND DELETED.店舗CD = INSERTED.店舗CD
		AND DELETED.仕入先CD = INSERTED.仕入先CD
		WHERE DELETED.企業CD <> INSERTED.企業CD
		OR DELETED.優先順位 <> INSERTED.優先順位
		OR DELETED.自動検品区分 <> INSERTED.自動検品区分
		OR INSERTED.企業CD IS NULL
	
	IF @Kigyo IS NOT Null
	BEGIN
		INSERT INTO M_履歴_店舗仕入先選択
			(企業CD,店舗CD,仕入先CD,優先順位,OB表改ﾍﾟｰｼﾞ有無,OB表出力有無,自動検品区分,ﾕｰｻﾞID,更新日付)	
		SELECT 企業CD,店舗CD,仕入先CD,優先順位,OB表改ﾍﾟｰｼﾞ有無,OB表出力有無,自動検品区分,ﾕｰｻﾞID,更新日付
		FROM DELETED
	END


/*=================================================
	食材検索時の中間テーブル生成フラグを立てる
	※配送店舗の設定が変わった場合全店舗に影響するので
	　生成漏れを防ぐため常に全店舗の生成ﾌﾗｸﾞをたてる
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
          OR DELETED.仕入先CD <> INSERTED.仕入先CD 
          OR DELETED.自動検品区分 <> INSERTED.自動検品区分 
          OR DELETED.取引終了日 <> INSERTED.取引終了日
	END

    UPDATE M_食材中間テーブル生成管理 
    SET
      生成ﾌﾗｸﾞ = 1
      , ﾕｰｻﾞID = ISNULL(@varUserID, 'TRIGGER')
      , 更新日付 = ISNULL(@varUpdateDate, @varSysDate) 
    FROM
      ( 
	    /* [M_店舗仕入先選択]削除時 または [M_店舗仕入先選択]更新時 */
        SELECT
          DELETED.企業CD 
        FROM
          DELETED 
        WHERE
          (@Kigyo IS NULL AND @delKigyo IS NOT NULL) 
          OR (@UpdateFlg IS NOT NULL)
        UNION 
		/* [M_店舗仕入先選択]登録時 または [M_店舗仕入先選択]更新時 */
        SELECT
          INSERTED.企業CD
        FROM
          INSERTED 
        WHERE
          (@Kigyo IS NOT NULL AND @delKigyo IS NULL) 
          OR (@UpdateFlg IS NOT NULL) 
      ) WK 
    WHERE
      WK.企業CD = M_食材中間テーブル生成管理.企業CD 

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

