if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PJ_受注確定照会_企業]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PJ_受注確定照会_企業]
GO



SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


CREATE PROCEDURE PJ_受注確定照会_企業
	@intGyousyaCd	int,			/*業者コード*/
	@intEigyosyoCd	int,			/*営業所コード*/
	@vcrHattyuubi	varchar(10),	/*発注日*/
	@Jyouken		int,			/*日付指定条件 0:受注日, 1:納品日*/
	@SessionId		varchar(20),	/*SESSIONID*/
	@SakuseiYmd		varchar(19)		/*作成日付*/
AS

/*ΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣ
//  関数名		: PJ_受注確定照会_企業 
//  版数		: 008
//  機能概要	: 受注確定照会のデータを作成
//  引数		: @intGyousyaCd 業者コード	@intEigyosyoCd 営業所コード
//  戻り値		: なし
//  備考		:
//  更新履歴　	: 2001/03/06 Ver 001 by 山本
//  更新履歴　	: 2001/04/12 Ver 002 by 山本
//  更新履歴　	: 2002/04/09 Ver 003 日付指定条件追加 by 宮城
//  更新履歴　	: 2002/05/23 Ver 004 発注締管理ファイルの変更対応 by 宮城
//  更新履歴　	: 2002/10/08 Ver 005 ワークに一旦格納 by 宮城
//  更新履歴　	: 2002/12/25 Rev 1.4.0 発注日なしの場合も表示 by 山村
//  更新履歴　	: 2004/05/14 Rev 4.5.14 新規伝票は対象外に修正 by 山村
//  更新履歴　	: 2006/05/17 Rev 6.5.17 SQL見直(実績/配送設定/取引店舗),簡素化 by 山村
//ΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣ*/


IF @Jyouken = 0
/*受注日指定*/

	BEGIN
		IF @intEigyosyoCd=0
		/*営業所CD=0*/

			BEGIN
				INSERT INTO WJ_受注確定照会_企業

				SELECT    @SessionId
						 ,@SakuseiYmd
						 ,TMP_企業選択.企業CD 
						 ,M_企業.企業略称 
						 ,ISNULL(TMP_受注状況.店舗件数,0) AS 受注状況分子
						 ,ISNULL(TMP_対象店舗.店舗数,0) AS 受注状況分母
						 ,ISNULL(TMP_受注状況.明細件数,0) AS 明細件数計 
						 ,ISNULL(TMP_受注状況.合計金額,0) AS 伝票金額計
						 ,TMP_発注締管理F.発注締時間 AS 締時間
						 ,TMP_企業仕入先.発注締時間 AS 標準締時間
						 ,ISNULL(TMP_対象店舗.店舗数,0) AS 仮対象店舗数
						 ,1
				FROM (SELECT 企業CD,仕入先CD FROM M_店舗仕入先選択 WHERE 仕入先CD = @intGyousyaCd GROUP BY 企業CD,仕入先CD) AS TMP_企業選択

				INNER JOIN M_企業
				ON TMP_企業選択.企業CD = M_企業.企業CD

				LEFT JOIN 
					 (SELECT 企業CD,仕入先CD,発注締時間 FROM M_企業仕入先 WHERE M_企業仕入先.仕入先CD = @intGyousyaCd) AS TMP_企業仕入先
				ON  TMP_企業選択.企業CD = TMP_企業仕入先.企業CD
				AND TMP_企業選択.仕入先CD = TMP_企業仕入先.仕入先CD

				LEFT JOIN (SELECT M_店舗仕入先選択.企業CD,M_店舗仕入先選択.仕入先CD,COUNT(M_店舗仕入先選択.店舗CD) 店舗数
						   FROM M_店舗仕入先選択 
						   LEFT JOIN M_仕入先営業所設定 
						   ON  M_店舗仕入先選択.企業CD = M_仕入先営業所設定.企業CD 
						   AND	M_店舗仕入先選択.店舗CD = M_仕入先営業所設定.店舗CD  
						   AND	M_店舗仕入先選択.仕入先CD = M_仕入先営業所設定.仕入先CD
						   WHERE M_店舗仕入先選択.仕入先CD = @intGyousyaCd AND M_仕入先営業所設定.仕入先CD Is Null
						   GROUP BY M_店舗仕入先選択.企業CD,M_店舗仕入先選択.仕入先CD) TMP_対象店舗
				ON  TMP_企業選択.企業CD = TMP_対象店舗.企業CD 
				AND	TMP_企業選択.仕入先CD = TMP_対象店舗.仕入先CD  

				LEFT JOIN
					 (SELECT 企業CD,仕入先CD,COUNT(店舗CD) 店舗件数,SUM(明細件数) AS 明細件数,SUM(合計金額) AS 合計金額 
					  FROM
						 (SELECT 企業CD,仕入先CD,店舗CD,SUM(明細件数) AS 明細件数,SUM(伝票合計金額) AS 合計金額
						  FROM S_入出荷予定伝票HF WHERE 仕入先CD = @intGyousyaCd AND 発注日 = @vcrHattyuubi AND 仕入先営業所CD = @intEigyosyoCd GROUP BY 企業CD,店舗CD,仕入先CD) AS TMP_店舗受注
					  GROUP BY 企業CD,仕入先CD) AS TMP_受注状況
				ON  TMP_企業選択.企業CD = TMP_受注状況.企業CD
				AND	TMP_企業選択.仕入先CD = TMP_受注状況.仕入先CD

				LEFT JOIN
					 (SELECT 企業CD,仕入先CD, 発注締時間 FROM H_発注締管理F WHERE 発注締日 = @vcrHattyuubi) TMP_発注締管理F
				ON  TMP_企業選択.企業CD = TMP_発注締管理F.企業CD
				AND TMP_企業選択.仕入先CD = TMP_発注締管理F.仕入先CD

				WHERE TMP_企業選択.仕入先CD = @intGyousyaCd
				AND (ISNULL(TMP_受注状況.店舗件数,0)<>0 or ISNULL(TMP_対象店舗.店舗数,0) <>0)

				ORDER BY TMP_企業選択.企業CD

			END

		ELSE
		/*営業所CD=指定営業所*/	
			BEGIN
				INSERT INTO WJ_受注確定照会_企業
				SELECT          @SessionId
						 ,@SakuseiYmd
					           ,[M_店舗仕入先選択].企業CD AS 企業CD
						 ,[M_企業].企業略称 AS 企業名称
				                     ,(CONVERT(varchar,COUNT(入出荷予定伝票HF.企業CD))) AS 受注状況分子
						 ,(CONVERT(varchar,SUM(M_仕入先営業所設定.chk_Cd))) AS 受注状況分母
						 ,ISNULL(SUM(入出荷予定伝票HF.合計明細件数),0) AS 明細件数計 
				                     ,ISNULL(SUM(入出荷予定伝票HF.合計伝票合計金額),0) AS 伝票金額計
				                     ,発注締管理F.発注締時間 AS 締時間
						 ,企業仕入先.発注締時間 AS 標準締時間
						 ,(CONVERT(varchar,COUNT(M_店舗仕入先選択.企業CD))) AS 仮対象店舗数
						 ,1
				FROM            [M_店舗仕入先選択]
						  LEFT JOIN
								  (SELECT 企業CD,店舗CD,仕入先CD,営業所CD,1 as chk_Cd FROM M_仕入先営業所設定 WHERE 仕入先CD = @intGyousyaCd
								   UNION
								   SELECT S_入出荷予定伝票HF.企業CD,S_入出荷予定伝票HF.店舗CD,S_入出荷予定伝票HF.仕入先CD,仕入先営業所CD as 営業所CD,0 as chk_Cd FROM S_入出荷予定伝票HF ,M_仕入先営業所設定
	                                WHERE S_入出荷予定伝票HF.仕入先CD = @intGyousyaCd
	                                  AND 発注日 = @vcrHattyuubi
	                                  AND 仕入先営業所CD = @intEigyosyoCd
									  AND S_入出荷予定伝票HF.企業CD=M_仕入先営業所設定.企業CD
									  AND S_入出荷予定伝票HF.店舗CD=M_仕入先営業所設定.店舗CD
									  AND S_入出荷予定伝票HF.仕入先CD=M_仕入先営業所設定.仕入先CD
									  AND S_入出荷予定伝票HF.仕入先営業所CD<>M_仕入先営業所設定.営業所CD) 
				                      	[M_仕入先営業所設定] ON 
				                      	[M_店舗仕入先選択].企業CD = [M_仕入先営業所設定].企業CD AND 
				                     	[M_店舗仕入先選択].店舗CD = [M_仕入先営業所設定].店舗CD AND 
				                      	[M_店舗仕入先選択].仕入先CD = [M_仕入先営業所設定].仕入先CD
						  INNER JOIN [M_企業]
						  ON [M_店舗仕入先選択].企業CD = [M_企業].企業CD
						  LEFT JOIN
				                          (SELECT 企業CD, 店舗CD, 仕入先CD, 
								SUM(明細件数) AS 合計明細件数,
								SUM(伝票合計金額) AS 合計伝票合計金額
				                           FROM     S_入出荷予定伝票HF
				                           WHERE   発注日 = @vcrHattyuubi
											 AND   仕入先営業所CD = @intEigyosyoCd
				                           GROUP BY 企業CD, 店舗CD, 仕入先CD) AS 入出荷予定伝票HF
						  ON 
				                      	[M_店舗仕入先選択].企業CD = 入出荷予定伝票HF.企業CD AND 
				                     	[M_店舗仕入先選択].店舗CD = 入出荷予定伝票HF.店舗CD AND 
				                      	[M_店舗仕入先選択].仕入先CD = 入出荷予定伝票HF.仕入先CD
						  LEFT JOIN 
						      (SELECT 企業CD,仕入先CD,発注締時間
						       FROM M_企業仕入先 
						       WHERE M_企業仕入先.仕入先CD=@intGyousyaCd) AS 企業仕入先
						  ON
							企業仕入先.企業CD = [M_企業].企業CD
						  LEFT OUTER JOIN
				                          (SELECT          企業CD,仕入先CD,発注締時間
				                             FROM             H_発注締管理F
				                             WHERE            発注締日 = @vcrHattyuubi) 発注締管理F
						  ON 
				                      	[M_店舗仕入先選択].企業CD = 発注締管理F.企業CD
							AND [M_店舗仕入先選択].仕入先CD = 発注締管理F.仕入先CD
				WHERE           ([M_店舗仕入先選択].仕入先CD = @intGyousyaCd) AND 
				                      (M_仕入先営業所設定.営業所CD = @intEigyosyoCd or M_仕入先営業所設定.chk_Cd=0)
				GROUP BY     [M_店舗仕入先選択].企業CD, [M_企業].企業略称, 
				                     発注締管理F.発注締時間,
						 企業仕入先.発注締時間
				ORDER BY     [M_店舗仕入先選択].企業CD
			END
	END

ELSE
/*納品日指定*/
BEGIN
	/*営業所コードがZERO→業者本部が仕入先のとき*/	
	IF @intEigyosyoCd=0
		BEGIN
			INSERT INTO WJ_受注確定照会_企業
			SELECT          @SessionId
					 ,@SakuseiYmd
					 ,[M_店舗仕入先選択].企業CD AS 企業CD
					 ,[M_企業].企業略称 AS 企業名称
			                     ,(CONVERT(varchar,COUNT(入出荷予定伝票HF.企業CD))) AS 受注状況分子
					 ,(CONVERT(varchar,SUM(CASE WHEN M_仕入先営業所設定.chk_Cd IS NULL THEN 1 ELSE 0 END))) AS 受注状況分母
					 ,ISNULL(SUM(入出荷予定伝票HF.合計明細件数),0) AS 明細件数計 
			                     ,ISNULL(SUM(入出荷予定伝票HF.合計伝票合計金額),0) AS 伝票金額計
			                     ,発注締管理F.発注締時間 AS 締時間
					 ,企業仕入先.発注締時間 AS 標準締時間
					 ,(CONVERT(varchar,COUNT(M_店舗仕入先選択.企業CD))) AS 仮対象店舗数
					 ,1
			FROM            [M_店舗仕入先選択]
					  LEFT JOIN
							  (SELECT 企業CD,店舗CD,仕入先CD,営業所CD,1 as chk_Cd FROM M_仕入先営業所設定 WHERE 仕入先CD = @intGyousyaCd
							   UNION
							   SELECT S_入出荷予定伝票HF.企業CD,S_入出荷予定伝票HF.店舗CD,S_入出荷予定伝票HF.仕入先CD,仕入先営業所CD as 営業所CD,0 as chk_Cd FROM S_入出荷予定伝票HF ,M_仕入先営業所設定
                                WHERE S_入出荷予定伝票HF.仕入先CD = @intGyousyaCd
                                  AND 仕入日 = @vcrHattyuubi
  								  AND 発注日 <> '' AND 発注日 is Not Null
                                AND 仕入先営業所CD = @intEigyosyoCd
								  AND S_入出荷予定伝票HF.企業CD=M_仕入先営業所設定.企業CD
								  AND S_入出荷予定伝票HF.店舗CD=M_仕入先営業所設定.店舗CD
								  AND S_入出荷予定伝票HF.仕入先CD=M_仕入先営業所設定.仕入先CD
								  AND S_入出荷予定伝票HF.仕入先営業所CD<>M_仕入先営業所設定.営業所CD) 
			                      	[M_仕入先営業所設定] ON 
			                      	[M_店舗仕入先選択].企業CD = [M_仕入先営業所設定].企業CD AND 
			                     	[M_店舗仕入先選択].店舗CD = [M_仕入先営業所設定].店舗CD AND 
			                      	[M_店舗仕入先選択].仕入先CD = [M_仕入先営業所設定].仕入先CD
					  INNER JOIN [M_企業]
					  ON [M_店舗仕入先選択].企業CD = [M_企業].企業CD
					  LEFT JOIN
			                          (SELECT 企業CD, 店舗CD, 仕入先CD, 
							SUM(明細件数) AS 合計明細件数,
							SUM(伝票合計金額) AS 合計伝票合計金額
			                           FROM     S_入出荷予定伝票HF
			                           WHERE   仕入日 = @vcrHattyuubi 
										 AND   発注日 <> '' AND 発注日 is Not Null
										 AND   仕入先営業所CD = @intEigyosyoCd
			                           GROUP BY 企業CD, 店舗CD, 仕入先CD) AS 入出荷予定伝票HF
					  ON 
			                      	[M_店舗仕入先選択].企業CD = 入出荷予定伝票HF.企業CD AND 
			                     	[M_店舗仕入先選択].店舗CD = 入出荷予定伝票HF.店舗CD AND 
			                      	[M_店舗仕入先選択].仕入先CD = 入出荷予定伝票HF.仕入先CD
					  LEFT JOIN 
					      (SELECT 企業CD,仕入先CD,発注締時間
					       FROM M_企業仕入先 
					       WHERE M_企業仕入先.仕入先CD=@intGyousyaCd) AS 企業仕入先
					  ON
						企業仕入先.企業CD = [M_企業].企業CD
					  LEFT OUTER JOIN
			                          (SELECT          企業CD, 仕入先CD,'' as 発注締時間
			                             FROM             H_発注締管理F
			                             WHERE            発注締日 = @vcrHattyuubi) 発注締管理F
					  ON 
			                      	[M_店舗仕入先選択].企業CD = 発注締管理F.企業CD
						AND [M_店舗仕入先選択].仕入先CD = 発注締管理F.仕入先CD
			WHERE           M_店舗仕入先選択.仕入先CD = @intGyousyaCd
					AND (M_仕入先営業所設定.企業CD IS NULL or M_仕入先営業所設定.chk_Cd=0)
			GROUP BY     [M_店舗仕入先選択].企業CD, [M_企業].企業略称, 
			                     発注締管理F.発注締時間,
					 企業仕入先.発注締時間
			ORDER BY     [M_店舗仕入先選択].企業CD
		END
	ELSE
		/*業者の営業所が仕入先のとき*/
		BEGIN
			INSERT INTO WJ_受注確定照会_企業
			SELECT          @SessionId
					 ,@SakuseiYmd
					 ,[M_店舗仕入先選択].企業CD AS 企業CD
					 ,[M_企業].企業略称 AS 企業名称
			                     ,(CONVERT(varchar,COUNT(入出荷予定伝票HF.企業CD))) AS 受注状況分子
					 ,(CONVERT(varchar,SUM(M_仕入先営業所設定.chk_Cd))) AS 受注状況分母
					 ,ISNULL(SUM(入出荷予定伝票HF.合計明細件数),0) AS 明細件数計 
			                     ,ISNULL(SUM(入出荷予定伝票HF.合計伝票合計金額),0) AS 伝票金額計
			                     ,発注締管理F.発注締時間 AS 締時間
					 ,企業仕入先.発注締時間 AS 標準締時間
					 ,(CONVERT(varchar,COUNT(M_店舗仕入先選択.企業CD))) AS 仮対象店舗数
					 ,1
			FROM            [M_店舗仕入先選択]
					  LEFT JOIN
							  (SELECT 企業CD,店舗CD,仕入先CD,営業所CD,1 as chk_Cd FROM M_仕入先営業所設定 WHERE 仕入先CD = @intGyousyaCd
							   UNION
							   SELECT S_入出荷予定伝票HF.企業CD,S_入出荷予定伝票HF.店舗CD,S_入出荷予定伝票HF.仕入先CD,仕入先営業所CD as 営業所CD,0 as chk_Cd FROM S_入出荷予定伝票HF ,M_仕入先営業所設定
                                WHERE S_入出荷予定伝票HF.仕入先CD = @intGyousyaCd
                                  AND 仕入日 = @vcrHattyuubi
								  AND 発注日 <> '' AND 発注日 is Not Null
                                  AND 仕入先営業所CD = @intEigyosyoCd
								  AND S_入出荷予定伝票HF.企業CD=M_仕入先営業所設定.企業CD
								  AND S_入出荷予定伝票HF.店舗CD=M_仕入先営業所設定.店舗CD
								  AND S_入出荷予定伝票HF.仕入先CD=M_仕入先営業所設定.仕入先CD
								  AND S_入出荷予定伝票HF.仕入先営業所CD<>M_仕入先営業所設定.営業所CD) 
			                      	[M_仕入先営業所設定] ON 
			                      	[M_店舗仕入先選択].企業CD = [M_仕入先営業所設定].企業CD AND 
			                     	[M_店舗仕入先選択].店舗CD = [M_仕入先営業所設定].店舗CD AND 
			                      	[M_店舗仕入先選択].仕入先CD = [M_仕入先営業所設定].仕入先CD
					  INNER JOIN [M_企業]
					  ON [M_店舗仕入先選択].企業CD = [M_企業].企業CD
					  LEFT JOIN
			                          (SELECT 企業CD, 店舗CD, 仕入先CD, 
							SUM(明細件数) AS 合計明細件数,
							SUM(伝票合計金額) AS 合計伝票合計金額
			                           FROM     S_入出荷予定伝票HF
			                           WHERE   仕入日 = @vcrHattyuubi 
										 AND   発注日 <> '' AND 発注日 is Not Null
										 AND   仕入先営業所CD = @intEigyosyoCd
			                           GROUP BY 企業CD, 店舗CD, 仕入先CD) AS 入出荷予定伝票HF
					  ON 
			                      	[M_店舗仕入先選択].企業CD = 入出荷予定伝票HF.企業CD AND 
			                     	[M_店舗仕入先選択].店舗CD = 入出荷予定伝票HF.店舗CD AND 
			                      	[M_店舗仕入先選択].仕入先CD = 入出荷予定伝票HF.仕入先CD
					  LEFT JOIN 
					      (SELECT 企業CD,仕入先CD,発注締時間
					       FROM M_企業仕入先 
					       WHERE M_企業仕入先.仕入先CD=@intGyousyaCd) AS 企業仕入先
					  ON
						企業仕入先.企業CD = [M_企業].企業CD
					  LEFT OUTER JOIN
			                          (SELECT          企業CD,仕入先CD,'' as 発注締時間
			                             FROM             H_発注締管理F
			                             WHERE            発注締日 = @vcrHattyuubi) 発注締管理F
					  ON 
			                      	[M_店舗仕入先選択].企業CD = 発注締管理F.企業CD
						AND [M_店舗仕入先選択].仕入先CD = 発注締管理F.仕入先CD
			WHERE           ([M_店舗仕入先選択].仕入先CD = @intGyousyaCd) AND 
			                     (M_仕入先営業所設定.営業所CD = @intEigyosyoCd or M_仕入先営業所設定.chk_Cd=0)
			GROUP BY     [M_店舗仕入先選択].企業CD, [M_企業].企業略称, 
			                     発注締管理F.発注締時間,
					 企業仕入先.発注締時間
			ORDER BY     [M_店舗仕入先選択].企業CD
		END

END










GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

