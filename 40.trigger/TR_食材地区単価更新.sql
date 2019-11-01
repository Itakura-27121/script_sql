SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_食材地区単価更新
GO


CREATE  TRIGGER TR_食材地区単価更新
ON M_食材地区単価
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■ 関数名   : TR_食材地区単価更新
■ 機能概要 : M_食材地区単価変更時の履歴保持対応
■ 備考     : 
■ 更新履歴 : 2007/04/16 新規作成 by 山村
■          : 2011/10/14 M_食材企業単価一覧の処理追加 by 鈴木
■          : 2013/11/26 旧食材ID枝番、新食材ID枝番の項目追加 by 安田
■			: Rev 17.9.19 No.17_052 食材マスタの中間テーブル構築(s-768) by 吉村み
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo			int
DECLARE @delKigyo		int
DECLARE @varSysDate		varchar(19)	/* ｼｽﾃﾑ日付 */
DECLARE @varUserID		varchar(8)	/* ﾕｰｻﾞID */
DECLARE @varUpdateDate	varchar(19)	/* 更新日付 */
DECLARE @UpdateFlg		int			/* 更新ﾌﾗｸﾞ(中間テーブルに影響がある項目が更新されたか判断するﾌﾗｸﾞ) */


    /* DELETEDテーブルからデータ取得 */
    INSERT INTO M_履歴_食材地区単価
        (企業CD,地区CD,企業食材CD,新仕入先開始日,旧食材ID,新食材ID,旧食材ID枝番,新食材ID枝番,ﾕｰｻﾞID,更新日付)
    SELECT 企業CD,地区CD,企業食材CD,新仕入先開始日,旧食材ID,新食材ID,旧食材ID枝番,新食材ID枝番,ﾕｰｻﾞID,更新日付
    FROM DELETED
    
    /* M_食材地区単価一覧からデータ削除 */
    DELETE 
      FROM M_食材地区単価一覧
      FROM M_食材地区単価一覧
     INNER JOIN
           DELETED
        ON M_食材地区単価一覧.企業CD = DELETED.企業CD
       AND M_食材地区単価一覧.地区CD = DELETED.地区CD
       AND M_食材地区単価一覧.企業食材CD = DELETED.企業食材CD
    
    /* M_食材地区単価一覧にデータ登録 */
    --旧食材ID
	INSERT INTO M_食材地区単価一覧( 
	  企業CD
	  , 地区CD
	  , 企業食材CD
	  , 開始日
	  , 終了日
	  , 食材ID
	  , 食材ID枝番
	  , 仕入先CD
	) 
	SELECT
	  INSERTED.企業CD
	  , INSERTED.地区CD
	  , INSERTED.企業食材CD
	  , '0000/00/00'
	  , INSERTED.新仕入先開始日
	  , INSERTED.旧食材ID
	  , INSERTED.旧食材ID枝番
	  , ISNULL(M_業者企業食材.業者CD,0) 
	FROM
	  INSERTED 
	  LEFT JOIN M_業者企業食材 WITH (NOLOCK) 
		ON INSERTED.旧食材ID = M_業者企業食材.食材ID
    --新食材ID
	INSERT INTO M_食材地区単価一覧( 
	  企業CD
	  , 地区CD
	  , 企業食材CD
	  , 開始日
	  , 終了日
	  , 食材ID
	  , 食材ID枝番
	  , 仕入先CD
	) 
	SELECT
	  INSERTED.企業CD
	  , INSERTED.地区CD
	  , INSERTED.企業食材CD
	  , INSERTED.新仕入先開始日
	  , '9999/99/99'
	  , INSERTED.新食材ID
	  , INSERTED.新食材ID枝番
	  , ISNULL(M_業者企業食材.業者CD,0) 
	FROM
	  INSERTED 
	  LEFT JOIN M_業者企業食材 WITH (NOLOCK) 
		ON INSERTED.新食材ID = M_業者企業食材.食材ID 
	WHERE
	  IsNull(INSERTED.新仕入先開始日, '9999/99/99') <> '9999/99/99'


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
		  OR DELETED.企業食材CD <> INSERTED.企業食材CD
		  OR DELETED.地区CD <> INSERTED.地区CD
		  OR DELETED.新仕入先開始日 <> INSERTED.新仕入先開始日 
		  OR DELETED.旧食材ID <> INSERTED.旧食材ID 
		  OR DELETED.新食材ID <> INSERTED.新食材ID
		  OR DELETED.旧食材ID枝番 <> INSERTED.旧食材ID枝番
		  OR DELETED.新食材ID枝番 <> INSERTED.新食材ID枝番
	END

	UPDATE M_食材中間テーブル生成管理 
	SET
	  生成ﾌﾗｸﾞ = 1
	  , ﾕｰｻﾞID = ISNULL(@varUserID, 'TRIGGER')
	  , 更新日付 = ISNULL(@varUpdateDate, @varSysDate) 
	FROM
	  ( 
	    /* [M_食材地区単価]削除時 または [M_食材地区単価]更新時 */
	    SELECT
	      DELETED.企業CD
	      , DELETED.地区CD 
	    FROM
	      DELETED 
	    WHERE
	      (@Kigyo IS NULL AND @delKigyo IS NOT NULL) 
	      OR (@UpdateFlg IS NOT NULL) 
	    UNION 
		/* [M_食材地区単価]登録時 または [M_食材地区単価]更新時 */
	    SELECT
	      INSERTED.企業CD
	      , INSERTED.地区CD 
	    FROM
	      INSERTED 
	    WHERE
	      (@Kigyo IS NOT NULL AND @delKigyo IS NULL) 
	      OR (@UpdateFlg IS NOT NULL)
	  ) WK 
	  INNER JOIN M_店舗 WITH (NOLOCK) 
	    ON WK.企業CD = M_店舗.企業CD 
	    AND WK.地区CD = M_店舗.地区CD 
	WHERE
	  WK.企業CD = M_食材中間テーブル生成管理.企業CD 
	  AND M_店舗.店舗CD = M_食材中間テーブル生成管理.店舗CD

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
