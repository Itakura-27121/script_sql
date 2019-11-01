SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO
DROP  TRIGGER TR_発注ｺﾝﾄﾛｰﾙ登録
GO


CREATE  TRIGGER TR_発注ｺﾝﾄﾛｰﾙ登録
ON 	M_発注ｺﾝﾄﾛｰﾙ
FOR INSERT
AS
/*
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
■	関数名		:	TR_発注ｺﾝﾄﾛｰﾙ登録
■	版数		:	001
■	機能概要	:	M_発注ｺﾝﾄﾛｰﾙ登録時の未締データチェック処理
■                              M_業者企業食材_承認履歴へのデータ登録処理
■	備考		:
■	更新履歴	: 	Rev 14.2.10  新規作成 by 土井
■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■■
*/

DECLARE @numKigyoCode	numeric(8, 0)		-- 企業CD
DECLARE @numGetCnt	numeric(8,0)		-- 取得結果レコード数

BEGIN
	/* -------------------- */
	/* 該当企業コードを取得 */
	/* -------------------- */
	SELECT @numKigyoCode = 企業CD
	  FROM INSERTED

	/* ------------------------------------------------ */
	/* H_発注予定F に未締のデータが残っているかチェック */
	/* ------------------------------------------------ */
	SET @numGetCnt = 0	
	IF @numKigyoCode IS NOT NULL
		SELECT @numGetCnt = COUNT(H_発注予定F.企業CD)
		  FROM H_発注予定F
		 WHERE H_発注予定F.企業CD = @numKigyoCode
		   AND IsNull(H_発注予定F.発注日, '') = ''


		/* ---------------------------------------- */
		/* 未締のデータ有りの場合、L_ﾒｰﾙFに登録する */
		/* ---------------------------------------- */
		IF @numGetCnt > 0
		    BEGIN
			--トランザクション
	            	BEGIN TRANSACTION	
					
	        	INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,企業名,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
                	VALUES ('TMFJ20', 'err-aspit@cosmicb.co.jp', 0, @numKigyoCode, '～ 発注コントロール登録 異常終了 ～', 0)

	                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,企業名,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        	        VALUES ('TMFJ20', 'err-aspit@cosmicb.co.jp', 1, @numKigyoCode, '発注予定に未締のデータが残っています。', 0)

	                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,企業名,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        	        VALUES ('TMFJ20', 'err-aspit@cosmicb.co.jp', 2, @numKigyoCode, 'データをご確認ください。', 0)

	                INSERT INTO L_ﾒｰﾙF (ProgramID,ﾒｰﾙｱﾄﾞﾚｽ,行番号,企業名,ﾒｯｾｰｼﾞ,送信者ﾌﾗｸﾞ) 
        	        VALUES ('TMFJ20', 'err-aspit@cosmicb.co.jp', 99999, @numKigyoCode, '以上', 0)

        	    	--コミット
            		COMMIT TRANSACTION

		    END

	/* ------------------------------------- */
	/* M_業者企業食材_承認履歴 へデータ登録  */
	/* ------------------------------------- */
	INSERT INTO M_業者企業食材_承認履歴
               (ステータス
               ,仕入先変更ID
               ,仕入先変更日時
               ,承認ID
               ,承認日時
               ,食材ID
               ,業者CD
               ,業者食材CD
               ,企業CD
               ,企業食材CD
               ,企業食材名称
               ,業者食材名称
               ,規格
               ,本部旧単価
               ,店舗旧単価
               ,店舗旧単価適用区分
               ,新単価開始日
               ,本部新単価
               ,店舗新単価
               ,店舗新単価適用区分
               ,発注単位
               ,発注入数
               ,単価単位
               ,プログラムID
               ,更新日時)
        SELECT  CASE WHEN IsNull(企業反映日付,'')='' THEN 0 
                     ELSE CASE WHEN 企業反映日付 >= IsNull(修正日付, IsNull(登録日付,'')) THEN 2
                               ELSE 1 END
                END
               ,IsNull(修正ﾕｰｻﾞID, 登録ﾕｰｻﾞID)
               ,IsNull(修正日付, 登録日付)
               ,企業反映ﾕｰｻﾞID
               ,企業反映日付
               ,食材ID
               ,業者CD
               ,業者食材CD
               ,企業CD
               ,企業食材CD
               ,企業食材名称
               ,業者食材名称
               ,規格
               ,本部旧売価
               ,店舗旧売価
               ,店舗旧単価適用区分
               ,新単価開始日
               ,本部新売価
               ,店舗新売価
               ,店舗新単価適用区分
               ,発注単位
               ,発注入数
               ,単価単位
               ,'tmfj20'
               ,REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')
          FROM M_業者企業食材
         WHERE 企業CD = @numKigyoCode


END

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO
