SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP  TRIGGER TR_祝祭日ﾏｽﾀ更新
GO

CREATE  TRIGGER TR_祝祭日ﾏｽﾀ更新
ON 	M_祝祭日
FOR INSERT,UPDATE,DELETE
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_祝祭日ﾏｽﾀ更新
■	版数		:	001
■	機能概要	:	祝祭日変更時処理
■	備考		:
■	更新履歴	: 	2001/10/15 	新規作成 by 山村
■              :   18.6.21 No.18_019  売上データダウンロード項目追加の件(s-843) by 藤本
■              :   18.11.22 【保守対応】Z_配信ﾌｧｲﾙ作成 企業CD=0データ登録部削除 by tamura
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

/* ------------- */
/* Z_年月日 更新 */
/* ------------- */

	/* DELETEDテーブルより更新 */
	/*   〇休日区分 */
	UPDATE Z_年月日
	SET
	  休日区分    =   CASE Z_年月日.曜日区分 
					     WHEN 7 THEN 1 
					     WHEN 1 THEN 2 ELSE 0 END
	FROM Z_年月日 
	  INNER JOIN DELETED
		ON Z_年月日.年月日 = DELETED.年月日 

	/*   〇休日前区分 */
	UPDATE Z_年月日
	SET
	   休日前区分 =   CASE Z_年月日.曜日区分  
					     WHEN 6 THEN 1 
					     WHEN 7 THEN 2 ELSE 0 END
	FROM Z_年月日 
	  INNER JOIN DELETED 
		ON Z_年月日.年月日 = DATEADD(day, - 1, DELETED.年月日)

		
	/* INSERTEDテーブルより更新 */
	/*   〇休日区分 */
	UPDATE Z_年月日
	SET
		休日区分   = 3
	FROM Z_年月日 
	  INNER JOIN INSERTED
		ON Z_年月日.年月日 = INSERTED.年月日 
		
	/*   〇休日前区分 */
	UPDATE Z_年月日
	SET
	   休日前区分 = 3
	FROM Z_年月日 
	  INNER JOIN INSERTED
		ON Z_年月日.年月日 = DATEADD(day, - 1, INSERTED.年月日)

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
