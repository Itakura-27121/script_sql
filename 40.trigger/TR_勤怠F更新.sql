
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER OFF
GO


CREATE  TRIGGER [dbo].[TR_勤怠F更新]
ON 	[dbo].[B_勤怠F]
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■  関数名      : TR_勤怠F更新
■  版数        : 17.8.23
■  機能概要    : 勤怠F変更時処理
■  備考        : 
■  更新履歴    : 2002/02/01 新規作成 by 山村
■              : 2002/04/11 複数年月日トリガがたたないバグ修正 by 山村
■              : 2002/08/26 空削除を行った場合のｴﾗｰ修正 by 山村
■              : 2003/08/22 変更分があった場合はDELETE-INSERTに変更 by 山村
■              : Rev 12.1.24 複数行のテーブル変更に対応 by 吉村
■              : Rev 12.8.3 デッドロック対策 by 鈴木
■              : Rev 17.8.23 No.16_070 【その他】サーバ負荷とエラー対策(s-9) システム日付 -3年以降のデータを対象とする by tamura
 *              : Rev 23.2.22  V2A9-511 旧勤怠DBデータ削除の件(help-8702) 削除時旧勤怠データ削除対象企業の場合は新たに集計対象データ作成しない by tamura
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @varSysDate  varchar(19)  /* ｼｽﾃﾑ日付 */
DECLARE @varDelDate  varchar(10)  /* 削除年月日 */
DECLARE @varInsDate  varchar(10)  /* 更新年月日 */
DECLARE @varTaisyoDate  varchar(10)  /* 対象年月日 */

	SET @varDelDate = ''
	SET @varInsDate = ''
	
	SELECT @varDelDate = MAX(DELETED.年月日) FROM DELETED
	SELECT @varInsDate = MAX(INSERTED.年月日) FROM INSERTED
	SELECT @varTaisyoDate = REPLACE(CONVERT(varchar,DATEADD(YYYY,-3,GETDATE()),120),'-','/')
	
	IF @varDelDate >= @varTaisyoDate OR @varInsDate >= @varTaisyoDate
	BEGIN
    
		/* SYSTEM日付取得 */
		SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')

		/* B_勤怠Fの変更行とB_勤怠Fの変更行に関連するB_応援Fの行をDELETE */
		DELETE 
		  FROM B_日別実働集計対象
		 WHERE EXISTS
				(SELECT *
				   FROM DELETED
				  WHERE DELETED.企業CD = B_日別実働集計対象.企業CD
					AND DELETED.店舗CD = B_日別実働集計対象.店舗CD
					AND DELETED.部署CD = B_日別実働集計対象.部署CD
					AND DELETED.年月日 = B_日別実働集計対象.年月日
				)
		DELETE 
		  FROM B_日別実働集計対象
		 WHERE EXISTS
				(SELECT *
				  FROM INSERTED
				 WHERE INSERTED.企業CD = B_日別実働集計対象.企業CD
				   AND INSERTED.店舗CD = B_日別実働集計対象.店舗CD
				   AND INSERTED.部署CD = B_日別実働集計対象.部署CD
				   AND INSERTED.年月日 = B_日別実働集計対象.年月日
				)
		DELETE 
		  FROM B_日別実働集計対象
		 WHERE EXISTS
				(SELECT *
				   FROM B_応援F
				  WHERE B_応援F.企業CD = B_日別実働集計対象.企業CD
					AND B_応援F.店舗CD = B_日別実働集計対象.店舗CD
					AND B_応援F.部署CD = B_日別実働集計対象.部署CD
					AND B_応援F.年月日 = B_日別実働集計対象.年月日
					AND EXISTS
						 (SELECT *
							FROM DELETED
						   WHERE DELETED.企業CD = B_応援F.企業CD
							 AND DELETED.社員CD = B_応援F.社員CD
							 AND DELETED.年月日 = B_応援F.年月日
						 )
				)
		DELETE 
		  FROM B_日別実働集計対象
		 WHERE EXISTS
				(SELECT *
				   FROM B_応援F
				  WHERE B_応援F.企業CD = B_日別実働集計対象.企業CD
					AND B_応援F.店舗CD = B_日別実働集計対象.店舗CD
					AND B_応援F.部署CD = B_日別実働集計対象.部署CD
					AND B_応援F.年月日 = B_日別実働集計対象.年月日
					AND EXISTS
						 (SELECT *
							FROM INSERTED
						   WHERE INSERTED.企業CD = B_応援F.企業CD
							 AND INSERTED.社員CD = B_応援F.社員CD
							 AND INSERTED.年月日 = B_応援F.年月日
						 )
				)
    
		/* B_勤怠Fの変更行とB_勤怠Fの変更行に関連するB_応援Fの行をINSERT */
		INSERT INTO B_日別実働集計対象 (企業CD,店舗CD,部署CD,年月日,ﾕｰｻﾞID,更新日付)
		SELECT DISTINCT MODIFIED.企業CD,MODIFIED.店舗CD,MODIFIED.部署CD,MODIFIED.年月日,'TRIGGER',@varSysDate
		  FROM (SELECT DISTINCT 企業CD,店舗CD,部署CD,年月日 FROM DELETED
					WHERE NOT EXISTS 
					 (SELECT * FROM 旧勤怠データ削除対象企業 WHERE 旧勤怠データ削除対象企業.企業CD=DELETED.企業CD)
				 UNION
				SELECT DISTINCT 企業CD,店舗CD,部署CD,年月日 FROM INSERTED
			   ) AS MODIFIED
		 UNION 
		SELECT DISTINCT B_応援F.企業CD,B_応援F.店舗CD,B_応援F.部署CD,B_応援F.年月日,'TRIGGER',@varSysDate FROM B_応援F
		 WHERE EXISTS
				(SELECT *
				  FROM (SELECT DISTINCT 企業CD,社員CD,年月日 FROM DELETED
						WHERE NOT EXISTS 
						 (SELECT * FROM 旧勤怠データ削除対象企業 WHERE 旧勤怠データ削除対象企業.企業CD=DELETED.企業CD)
						 UNION
						SELECT DISTINCT 企業CD,社員CD,年月日 FROM INSERTED
					   ) AS MODIFIED
				 WHERE MODIFIED.企業CD = B_応援F.企業CD
				   AND MODIFIED.社員CD = B_応援F.社員CD
				   AND MODIFIED.年月日 = B_応援F.年月日
				)
	END

GO

ALTER TABLE [dbo].[B_勤怠F] ENABLE TRIGGER [TR_勤怠F更新]
GO


