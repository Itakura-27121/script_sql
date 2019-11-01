SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  TRIGGER TR_応援F更新
GO

CREATE  TRIGGER TR_応援F更新
ON 	B_応援F
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■  関数名      : TR_応援F更新
■  版数        : 12.8.3
■  機能概要    : 応援F変更時処理
■  備考        : 
■  更新履歴    : 2002/02/04 新規作成 by 山村
■              : 2002/04/19 複数件対応(バグ修正) by 山村
■              : Rev 12.1.24 複数行のテーブル変更に対応 by 吉村
■              : Rev 12.8.3 デッドロック対策 by 鈴木
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @varSysDate  varchar(19)  /* ｼｽﾃﾑ日付 */

    /* SYSTEM日付取得 */
    SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

    /* B_応援Fの変更行とB_応援Fの変更行に関連するB_勤怠Fの行をDELETE */
    DELETE FROM B_日別実働集計対象
     WHERE EXISTS
            (SELECT *
               FROM DELETED
              WHERE DELETED.企業CD = B_日別実働集計対象.企業CD
                AND DELETED.店舗CD = B_日別実働集計対象.店舗CD
                AND DELETED.部署CD = B_日別実働集計対象.部署CD
                AND DELETED.年月日 = B_日別実働集計対象.年月日
            )
    DELETE FROM B_日別実働集計対象
     WHERE EXISTS
            (SELECT *
               FROM INSERTED
              WHERE INSERTED.企業CD = B_日別実働集計対象.企業CD
                AND INSERTED.店舗CD = B_日別実働集計対象.店舗CD
                AND INSERTED.部署CD = B_日別実働集計対象.部署CD
                AND INSERTED.年月日 = B_日別実働集計対象.年月日
            )
    DELETE FROM B_日別実働集計対象
     WHERE EXISTS
            (SELECT * FROM B_勤怠F
              WHERE B_勤怠F.企業CD = B_日別実働集計対象.企業CD
                AND B_勤怠F.店舗CD = B_日別実働集計対象.店舗CD
                AND B_勤怠F.部署CD = B_日別実働集計対象.部署CD
                AND B_勤怠F.年月日 = B_日別実働集計対象.年月日
                AND EXISTS
                     (SELECT *
                        FROM DELETED
                       WHERE DELETED.企業CD = B_勤怠F.企業CD
                         AND DELETED.社員CD = B_勤怠F.社員CD
                         AND DELETED.年月日 = B_勤怠F.年月日
                     )
            )
    DELETE FROM B_日別実働集計対象
     WHERE EXISTS
            (SELECT *
               FROM B_勤怠F
              WHERE B_勤怠F.企業CD = B_日別実働集計対象.企業CD
                AND B_勤怠F.店舗CD = B_日別実働集計対象.店舗CD
                AND B_勤怠F.部署CD = B_日別実働集計対象.部署CD
                AND B_勤怠F.年月日 = B_日別実働集計対象.年月日
                AND EXISTS
                     (SELECT *
                        FROM INSERTED
                       WHERE INSERTED.企業CD = B_勤怠F.企業CD
                         AND INSERTED.社員CD = B_勤怠F.社員CD
                         AND INSERTED.年月日 = B_勤怠F.年月日
                     )
            )
    
    /* B_応援Fの変更行とB_応援Fの変更行に関連するB_勤怠Fの行をINSERT */
    INSERT INTO B_日別実働集計対象 (企業CD,店舗CD,部署CD,年月日,ﾕｰｻﾞID,更新日付)
    SELECT MODIFIED.企業CD,MODIFIED.店舗CD,MODIFIED.部署CD,MODIFIED.年月日,'TRIGGER',@varSysDate
      FROM (SELECT DISTINCT 企業CD,店舗CD,部署CD,年月日 FROM DELETED
             UNION 
            SELECT DISTINCT 企業CD,店舗CD,部署CD,年月日 FROM INSERTED
           ) AS MODIFIED
     UNION 
    SELECT DISTINCT B_勤怠F.企業CD,B_勤怠F.店舗CD,B_勤怠F.部署CD,B_勤怠F.年月日,'TRIGGER',@varSysDate
      FROM B_勤怠F
     WHERE EXISTS
            (SELECT *
               FROM (SELECT DISTINCT 企業CD,社員CD,年月日 FROM DELETED
                      UNION 
                     SELECT DISTINCT 企業CD,社員CD,年月日 FROM INSERTED
                    ) AS MODIFIED
              WHERE MODIFIED.企業CD = B_勤怠F.企業CD
                AND MODIFIED.社員CD = B_勤怠F.社員CD
                AND MODIFIED.年月日 = B_勤怠F.年月日
            )

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
