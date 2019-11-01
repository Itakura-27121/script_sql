SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  TRIGGER TR_仕入F更新
GO

CREATE  TRIGGER TR_仕入F更新
ON 	S_仕入伝票HF

FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_仕入F更新
■	版数		:	8.2.3
■	機能概要	:	仕入伝票HF変更時処理
■	備考		:
■	更新履歴	: 	2004/10/05 	新規作成 by 山村
■	            :   2008/02/03  削除時にもトリガを実施するように変更
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */

	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */


	DELETE WS_仕入実績集計F FROM WS_仕入実績集計F INNER JOIN DELETED 
		ON 	WS_仕入実績集計F.企業CD = DELETED.企業CD
		AND WS_仕入実績集計F.企業伝票番号 = DELETED.企業伝票番号
		AND WS_仕入実績集計F.精算仕入日 = DELETED.精算仕入日

	INSERT INTO WS_仕入実績集計F (企業CD,企業伝票番号,店舗CD,部門CD,仕入先CD,精算仕入日,伝票区分,ﾕｰｻﾞID,更新日付) 
		SELECT DISTINCT DELETED.企業CD,
			   DELETED.企業伝票番号,
			   DELETED.店舗CD,
			   DELETED.部門CD,
			   DELETED.仕入先CD,
			   DELETED.精算仕入日,
			   DELETED.伝票区分,
			   DELETED.ﾕｰｻﾞID,
			   @varSysDate 
		FROM DELETED 

	DELETE WS_仕入実績集計F FROM WS_仕入実績集計F INNER JOIN INSERTED 
		ON 	WS_仕入実績集計F.企業CD = INSERTED.企業CD
		AND WS_仕入実績集計F.企業伝票番号 = INSERTED.企業伝票番号
		AND WS_仕入実績集計F.精算仕入日 = INSERTED.精算仕入日

	INSERT INTO WS_仕入実績集計F (企業CD,企業伝票番号,店舗CD,部門CD,仕入先CD,精算仕入日,伝票区分,ﾕｰｻﾞID,更新日付) 
		SELECT DISTINCT INSERTED.企業CD,
			   INSERTED.企業伝票番号,
			   INSERTED.店舗CD,
			   INSERTED.部門CD,
			   INSERTED.仕入先CD,
			   INSERTED.精算仕入日,
			   INSERTED.伝票区分,
			   INSERTED.ﾕｰｻﾞID,
			   @varSysDate 
		FROM INSERTED 

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
