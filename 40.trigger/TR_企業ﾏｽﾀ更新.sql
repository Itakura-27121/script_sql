SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  TRIGGER TR_企業ﾏｽﾀ更新
GO

CREATE  TRIGGER TR_企業ﾏｽﾀ更新
ON 	M_企業
FOR INSERT,UPDATE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_企業ﾏｽﾀ更新
■	版数		:	001
■	機能概要	:	企業変更時処理
■	備考		:
■	更新履歴	: 	2001/10/15 	新規作成 by 山村
■	更新履歴	: 	2002/08/07 	項目限定 by 宮城
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/
DECLARE @Kigyo int
DECLARE @chkKigyo int
DECLARE @varSysDate		varchar(19)		/* ｼｽﾃﾑ日付 */

	SET @varSysDate=REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')			/* SYSTEM日付取得 */
	SET @Kigyo = Null
	
	SELECT @Kigyo = INSERTED.企業CD 
		FROM DELETED,INSERTED
		WHERE DELETED.企業CD <> INSERTED.企業CD
		OR DELETED.企業名称 <> INSERTED.企業名称
		OR DELETED.企業略称 <> INSERTED.企業略称
		OR DELETED.決算月 <> INSERTED.決算月
		OR DELETED.決算日 <> INSERTED.決算日
		OR DELETED.締日 <> INSERTED.締日
		OR DELETED.消費税区分 <> INSERTED.消費税区分
		OR DELETED.消費税計算区分 <> INSERTED.消費税計算区分
		OR DELETED.合計端数処理区分 <> INSERTED.合計端数処理区分
		OR DELETED.週初日 <> INSERTED.週初日
		OR DELETED.週初曜日 <> INSERTED.週初曜日
		OR DELETED.年度ﾌﾗｸﾞ <> INSERTED.年度ﾌﾗｸﾞ
		OR DELETED.月度ﾌﾗｸﾞ <> INSERTED.月度ﾌﾗｸﾞ	
	
	IF @Kigyo IS NOT Null
	BEGIN
		SET @chkKigyo=Null
		SELECT @chkKigyo=企業CD FROM  Z_配信ﾌｧｲﾙ作成 WHERE 企業CD =  @Kigyo AND 店舗CD = 0
		IF @chkKigyo IS Null
			INSERT INTO Z_配信ﾌｧｲﾙ作成 (企業CD,店舗CD,ﾕｰｻﾞID,更新日付) VALUES (@Kigyo,0,'TRIGGER',@varSysDate)
	END
GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
