--*************************************************************
--****** オブジェクト : ビュー [toho].[PE_曜日時間別平均売上計算]
--****** 更新履歴 　　: Revision 1.0.0 2002/02/26 新規作成 Yamamura.
--****** 更新履歴 　　: Revision 1.0.1 2002/04/24 シフト開始時間の売上が計算されない Yamamura.
--****** 更新履歴 　　: Revision 6.7.27 2006/07/27 ﾚｽﾎﾟﾝｽ改善(暫定) Yamamura.
--*************************************************************
SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO

DROP PROCEDURE PE_曜日時間別平均売上計算
GO

CREATE PROCEDURE PE_曜日時間別平均売上計算
			@apintKigyoCd			NUMERIC(8,0), 						--企業CD
			@apintTenpoCd			NUMERIC(4,0),						--店舗CD
			@UserId					varchar(8)
AS


	DELETE FROM E_ｼﾌﾄ売上割合F WHERE 企業CD = @apintKigyoCd AND 店舗CD = @apintTenpoCd

	IF @@error <> 0 GOTO Error_RollBack

	INSERT INTO E_ｼﾌﾄ売上割合F ( 
		企業CD,
		店舗CD,
		時間,
		分,
		曜日,
		O平均売上金額,
		O金額構成比,
		O平均売上客数,
		O客数構成比,
		S平均売上金額,
		S金額構成比,
		S平均売上客数,
		S客数構成比,
		ﾕｰｻﾞID,
		更新日付)
	SELECT  A_日別時間売上F.企業CD,
			A_日別時間売上F.店舗CD,
			A_日別時間売上F.時間,
			CASE WHEN 分析時間単位=1 THEN A_日別時間売上F.分 ELSE 0 END AS 分,
			A_日別売上F.曜日区分 AS 曜日,
			ROUND(SUM(O金額)/WK_日数.件数,0) AS O平均売上金額,
			ROUND(CASE WHEN WE_曜日別平均売上.O平均売上=0 THEN 0 ELSE ROUND(SUM(O金額)/WK_日数.件数,0)/ROUND(WE_曜日別平均売上.O平均売上,0) END,4) AS O金額構成比,
			ROUND(SUM(O客数)/WK_日数.件数,0) AS O平均売上客数,
			ROUND(CASE WHEN WE_曜日別平均売上.O平均客数=0 THEN 0 ELSE ROUND(SUM(O客数)/WK_日数.件数,0)/ROUND(WE_曜日別平均売上.O平均客数,0) END,4) AS O客数構成比,
			ROUND(SUM(S金額)/WK_日数.件数,0) AS S平均売上金額,
			ROUND(CASE WHEN WE_曜日別平均売上.S平均売上=0 THEN 0 ELSE ROUND(SUM(S金額)/WK_日数.件数,0)/ROUND(WE_曜日別平均売上.S平均売上,0) END,4) AS S金額構成比,
			ROUND(SUM(S客数)/WK_日数.件数,0) AS S平均売上客数,
			ROUND(CASE WHEN WE_曜日別平均売上.S平均客数=0 THEN 0 ELSE ROUND(SUM(S客数)/WK_日数.件数,0)/ROUND(WE_曜日別平均売上.S平均客数,0) END,4) AS S客数構成比,
			@UserId,
			REPLACE(CONVERT(varchar,GETDATE(),120),'-','/')	
	FROM	
		A_日別時間売上F INNER JOIN A_日別売上F 
	ON 	A_日別売上F.企業CD= A_日別時間売上F.企業CD
	AND A_日別売上F.店舗CD= A_日別時間売上F.店舗CD
	AND A_日別売上F.売上日= A_日別時間売上F.売上日
	INNER JOIN M_ｼﾌﾄ基本 ON A_日別時間売上F.企業CD = M_ｼﾌﾄ基本.企業CD 
	INNER JOIN
		(SELECT 企業CD, 店舗CD, 曜日区分, 
				(CASE WHEN COUNT(企業CD)=0 THEN 1 ELSE CASE WHEN COUNT(企業CD)>=3 THEN 2 ELSE COUNT(企業CD) END END) AS 件数
                 FROM	A_日別売上F 
				 WHERE  売上日 BETWEEN 
						SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-28,GETDATE()),120),'-','/'),1,10) 
					AND SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-1,GETDATE()),120),'-','/'),1,10)
                 GROUP BY     企業CD, 店舗CD, 曜日区分) WK_日数
	ON 	WK_日数.企業CD = A_日別時間売上F.企業CD
	AND	WK_日数.店舗CD = A_日別時間売上F.店舗CD
	AND WK_日数.曜日区分 = A_日別売上F.曜日区分
	INNER JOIN WE_曜日別平均売上 
		ON 	A_日別売上F.企業CD= WE_曜日別平均売上.企業CD
		AND A_日別売上F.店舗CD= WE_曜日別平均売上.店舗CD
		AND A_日別売上F.曜日区分= WE_曜日別平均売上.曜日区分
	WHERE           
		A_日別時間売上F.売上日 BETWEEN 
			SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-28,GETDATE()),120),'-','/'),1,10) 
		AND SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-1,GETDATE()),120),'-','/'),1,10)
		AND NOT CONVERT(varchar,A_日別時間売上F.企業CD)+A_日別時間売上F.売上日+CONVERT(varchar,A_日別売上F.店舗CD) IN (
			SELECT 	CONVERT(varchar,A_日別売上F.企業CD)+MIN(売上日)+CONVERT(varchar,A_日別売上F.店舗CD) AS 売上日 
			FROM 	
			(SELECT * FROM A_日別売上F 
					 WHERE  売上日 BETWEEN 
							SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-28,GETDATE()),120),'-','/'),1,10) 
						AND SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-1,GETDATE()),120),'-','/'),1,10)
						AND 企業CD = @apintKigyoCd AND 店舗CD = @apintTenpoCd ) A_日別売上F
			INNER JOIN
				(SELECT 企業CD, 店舗CD, 曜日区分,MAX(純売上) AS 純売上, COUNT(企業CD) AS 件数 
				 FROM 	A_日別売上F
				 WHERE  売上日 BETWEEN 
					 SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-28,GETDATE()),120),'-','/'),1,10) 
				 AND SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-1,GETDATE()),120),'-','/'),1,10)
				 GROUP BY	企業CD, 店舗CD, 曜日区分) MAX_売上 
			ON
				A_日別売上F.企業CD= MAX_売上.企業CD
				AND A_日別売上F.店舗CD= MAX_売上.店舗CD
				AND A_日別売上F.曜日区分= MAX_売上.曜日区分
				AND A_日別売上F.純売上= MAX_売上.純売上
				AND 件数>3
			WHERE	A_日別売上F.売上日 BETWEEN 
				SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-28,GETDATE()),120),'-','/'),1,10) 
			AND SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-1,GETDATE()),120),'-','/'),1,10)
			GROUP BY A_日別売上F.企業CD,A_日別売上F.店舗CD, MAX_売上.店舗CD, A_日別売上F.曜日区分
			UNION
			SELECT 	CONVERT(varchar,A_日別売上F.企業CD)+MIN(売上日)+CONVERT(varchar,A_日別売上F.店舗CD) AS 売上日 
			FROM 	
			(SELECT * FROM A_日別売上F 
					 WHERE  売上日 BETWEEN 
							SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-28,GETDATE()),120),'-','/'),1,10) 
						AND SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-1,GETDATE()),120),'-','/'),1,10)
						AND 企業CD = @apintKigyoCd AND 店舗CD = @apintTenpoCd ) A_日別売上F
			INNER JOIN
				(SELECT 企業CD, 店舗CD, 曜日区分,MIN(純売上) AS 純売上, COUNT(企業CD) AS 件数 
				 FROM 	A_日別売上F
				 WHERE  売上日 BETWEEN 
					 SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-28,GETDATE()),120),'-','/'),1,10) 
			     AND SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-1,GETDATE()),120),'-','/'),1,10)
				 GROUP BY	企業CD, 店舗CD, 曜日区分) MIN_売上 
			ON
				A_日別売上F.企業CD= MIN_売上.企業CD
				AND A_日別売上F.店舗CD= MIN_売上.店舗CD
				AND A_日別売上F.曜日区分= MIN_売上.曜日区分
				AND A_日別売上F.純売上= MIN_売上.純売上
				AND 件数>2
			WHERE	A_日別売上F.売上日 BETWEEN 
				SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-28,GETDATE()),120),'-','/'),1,10) 
			AND SUBSTRING(REPLACE(CONVERT(varchar,DATEADD(d,-1,GETDATE()),120),'-','/'),1,10)
			GROUP BY A_日別売上F.企業CD,A_日別売上F.店舗CD, MIN_売上.店舗CD, A_日別売上F.曜日区分)
	AND CASE WHEN RIGHT('00' + CONVERT(varchar,A_日別時間売上F.時間),2) + ':' + RIGHT('00' + CONVERT(varchar,A_日別時間売上F.分),2) < M_ｼﾌﾄ基本.開始時間 THEN
			RIGHT('00' + CONVERT(varchar,A_日別時間売上F.時間+24),2) + ':' + RIGHT('00' + CONVERT(varchar,A_日別時間売上F.分),2) 
		ELSE
			RIGHT('00' + CONVERT(varchar,A_日別時間売上F.時間),2) + ':' + RIGHT('00' + CONVERT(varchar,A_日別時間売上F.分),2) END 
		>= M_ｼﾌﾄ基本.開始時間 
	AND CASE WHEN RIGHT('00' + CONVERT(varchar,A_日別時間売上F.時間),2) + ':' + RIGHT('00' + CONVERT(varchar,A_日別時間売上F.分),2) < M_ｼﾌﾄ基本.開始時間 THEN
			RIGHT('00' + CONVERT(varchar,A_日別時間売上F.時間+24),2) + ':' + RIGHT('00' + CONVERT(varchar,A_日別時間売上F.分),2) 
		ELSE
			RIGHT('00' + CONVERT(varchar,A_日別時間売上F.時間),2) + ':' + RIGHT('00' + CONVERT(varchar,A_日別時間売上F.分),2) END 
		< CASE WHEN M_ｼﾌﾄ基本.開始時間 >= M_ｼﾌﾄ基本.終了時間 THEN 
				RIGHT('00' + LEFT(M_ｼﾌﾄ基本.終了時間,2)+24,2) + ':' + RIGHT(M_ｼﾌﾄ基本.終了時間,2)
			ELSE
				M_ｼﾌﾄ基本.終了時間 END
	AND A_日別時間売上F.企業CD = @apintKigyoCd AND A_日別時間売上F.店舗CD = @apintTenpoCd
	GROUP BY 	A_日別時間売上F.企業CD, A_日別時間売上F.店舗CD, A_日別時間売上F.時間,
				CASE WHEN 分析時間単位=1 THEN A_日別時間売上F.分 ELSE 0 END,A_日別売上F.曜日区分,WK_日数.件数,
				WE_曜日別平均売上.O平均売上,WE_曜日別平均売上.O平均客数,WE_曜日別平均売上.S平均売上,WE_曜日別平均売上.S平均客数

	IF @@error <> 0 GOTO Error_RollBack

	RETURN 0

/* エラー時処理 */
Error_RollBack:

	RETURN 99

GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

