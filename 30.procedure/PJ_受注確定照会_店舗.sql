if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PJ_受注確定照会_店舗]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PJ_受注確定照会_店舗]
GO


SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO




CREATE      PROCEDURE PJ_受注確定照会_店舗
          @intGyousyaCd int,
	@intEigyosyoCd int,
          @intSelectKigyoCd int,
          @vcrHattyuubi varchar(10),
	@Jyoken int
AS
/*ΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣ
//  関数名		: PJ_受注確定照会_店舗					 
//  版数		: 001								 
//  機能概要		: 受注確定照会のデータを作成(店舗ごとのデータ)		 
//  引数		: @intGyousyaCd 業者コード	@intEigyosyoCd 営業所コード					 
//			: @intSelectKigyoCd 選択企業CD(前画面にて指定) @vcrHattyuubi:発注日
//  戻り値		: なし							 
//  備考		:								 
//  更新履歴　	: 2001/03/06 Ver 001 by 山本
//  更新履歴　	: 2002/04/09 Ver 002 日付指定条件追加 by 宮城				 
//  更新履歴　	: 2002/12/24 Rev 1.2.0 営業所変更時対応 by 山村				 
//  更新履歴　	: 2004/05/14 Rev 4.5.14 新規伝票は対象外に修正 by 山村
//ΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣΣ*/
if @Jyoken = 0
BEGIN
	IF @intEigyosyoCd=0
		BEGIN
			SELECT          [M_店舗仕入先選択].店舗CD AS 店舗CD
					 ,店舗M.店舗名称 AS 店舗名称
			                     ,COUNT(発注確定管理F.店舗CD) AS 受注状況
					 ,ISNULL(SUM(入出荷予定伝票HF.合計明細件数),0) AS 明細件数計 
			                     ,ISNULL(SUM(入出荷予定伝票HF.合計伝票合計金額),0) AS 伝票金額計
			                     ,発注確定管理F.確定日時 AS 最終発注時間
			FROM            ((([M_店舗仕入先選択]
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
			                      	[M_店舗仕入先選択].仕入先CD = [M_仕入先営業所設定].仕入先CD)
					  INNER JOIN (SELECT 店舗CD,店舗名称,企業CD
							FROM M_店舗
                                       				WHERE  企業CD=  @intSelectKigyoCd
 							) AS 店舗M
					  ON M_店舗仕入先選択.店舗CD =店舗M.店舗CD) 
					  LEFT JOIN
			                          (SELECT 企業CD, 店舗CD, 仕入先CD, 
							SUM(明細件数) AS 合計明細件数,
							SUM(伝票合計金額) AS 合計伝票合計金額
			                           FROM     S_入出荷予定伝票HF
			                           WHERE   発注日 = @vcrHattyuubi
										 AND   仕入先営業所CD = @intEigyosyoCd
							AND 企業CD = @intSelectKigyoCd
			                           GROUP BY 企業CD, 店舗CD, 仕入先CD) AS 入出荷予定伝票HF
					  ON 
			                      	[M_店舗仕入先選択].企業CD = 入出荷予定伝票HF.企業CD AND 
			                     	[M_店舗仕入先選択].店舗CD = 入出荷予定伝票HF.店舗CD AND 
			                      	[M_店舗仕入先選択].仕入先CD = 入出荷予定伝票HF.仕入先CD)
					  LEFT JOIN  (SELECT 企業CD,店舗CD,確定日時
							FROM H_発注確定管理F
							WHERE 発注日 = @vcrHattyuubi
							AND 企業CD = @intSelectKigyoCd
							) AS 発注確定管理F
		 			  ON M_店舗仕入先選択.店舗CD = 発注確定管理F.店舗CD
			WHERE           M_店舗仕入先選択.仕入先CD = @intGyousyaCd
					 AND M_店舗仕入先選択.企業CD = @intSelectKigyoCd
					 AND (M_仕入先営業所設定.企業CD IS NULL or M_仕入先営業所設定.chk_Cd=0)
			GROUP BY     [M_店舗仕入先選択].店舗CD, 店舗M.店舗名称, 
			                     発注確定管理F.確定日時
			ORDER BY     [M_店舗仕入先選択].店舗CD
		END
	ELSE
		BEGIN
			SELECT          [M_店舗仕入先選択].店舗CD AS 店舗CD
					 ,店舗M.店舗名称 AS 店舗名称
			                     ,COUNT(発注確定管理F.店舗CD) AS 受注状況
					 ,ISNULL(SUM(入出荷予定伝票HF.合計明細件数),0) AS 明細件数計 
			                     ,ISNULL(SUM(入出荷予定伝票HF.合計伝票合計金額),0) AS 伝票金額計
			                     ,発注確定管理F.確定日時 AS 最終発注時間
			FROM            ((([M_店舗仕入先選択]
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
			                      	[M_店舗仕入先選択].仕入先CD = [M_仕入先営業所設定].仕入先CD)
					  INNER JOIN (SELECT 店舗CD,店舗名称,企業CD
							FROM M_店舗
                                       				WHERE  企業CD=  @intSelectKigyoCd
 							) AS 店舗M
					  ON M_店舗仕入先選択.店舗CD =店舗M.店舗CD) 
					  LEFT JOIN
			                          (SELECT 企業CD, 店舗CD, 仕入先CD, 
							SUM(明細件数) AS 合計明細件数,
							SUM(伝票合計金額) AS 合計伝票合計金額
			                           FROM     S_入出荷予定伝票HF
			                           WHERE   発注日 = @vcrHattyuubi
										 AND   仕入先営業所CD = @intEigyosyoCd
							AND 企業CD = @intSelectKigyoCd
			                           GROUP BY 企業CD, 店舗CD, 仕入先CD) AS 入出荷予定伝票HF
					  ON 
			                      	[M_店舗仕入先選択].企業CD = 入出荷予定伝票HF.企業CD AND 
			                     	[M_店舗仕入先選択].店舗CD = 入出荷予定伝票HF.店舗CD AND 
			                      	[M_店舗仕入先選択].仕入先CD = 入出荷予定伝票HF.仕入先CD)
					  LEFT JOIN  (SELECT 企業CD,店舗CD,確定日時
							FROM H_発注確定管理F
							WHERE 発注日 = @vcrHattyuubi
							AND 企業CD = @intSelectKigyoCd
							) AS 発注確定管理F
		 			  ON M_店舗仕入先選択.店舗CD = 発注確定管理F.店舗CD
			WHERE           M_店舗仕入先選択.仕入先CD = @intGyousyaCd
					 AND M_店舗仕入先選択.企業CD = @intSelectKigyoCd
					 AND (M_仕入先営業所設定.営業所CD = @intEigyosyoCd or M_仕入先営業所設定.chk_Cd=0)
			GROUP BY     [M_店舗仕入先選択].店舗CD, 店舗M.店舗名称, 
			                     発注確定管理F.確定日時
			ORDER BY     [M_店舗仕入先選択].店舗CD
		END	
END 
ELSE
BEGIN
	IF @intEigyosyoCd=0
		BEGIN
			SELECT          [M_店舗仕入先選択].店舗CD AS 店舗CD
					 ,店舗M.店舗名称 AS 店舗名称
			                     ,COUNT(発注確定管理F.店舗CD) AS 受注状況
					 ,ISNULL(SUM(入出荷予定伝票HF.合計明細件数),0) AS 明細件数計 
			                     ,ISNULL(SUM(入出荷予定伝票HF.合計伝票合計金額),0) AS 伝票金額計
			                     ,発注確定管理F.確定日時 AS 最終発注時間
			FROM            ((([M_店舗仕入先選択]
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
			                      	[M_店舗仕入先選択].仕入先CD = [M_仕入先営業所設定].仕入先CD)
					  INNER JOIN (SELECT 店舗CD,店舗名称,企業CD
							FROM M_店舗
                                       				WHERE  企業CD=  @intSelectKigyoCd
 							) AS 店舗M
					  ON M_店舗仕入先選択.店舗CD =店舗M.店舗CD) 
					  LEFT JOIN
			                          (SELECT 企業CD, 店舗CD, 仕入先CD, 
							SUM(明細件数) AS 合計明細件数,
							SUM(伝票合計金額) AS 合計伝票合計金額
			                           FROM     S_入出荷予定伝票HF
			                           WHERE   仕入日 = @vcrHattyuubi
								  		 AND   発注日 <> '' AND 発注日 is Not Null
										 AND   仕入先営業所CD = @intEigyosyoCd
							AND 企業CD = @intSelectKigyoCd
			                           GROUP BY 企業CD, 店舗CD, 仕入先CD) AS 入出荷予定伝票HF
					  ON 
			                      	[M_店舗仕入先選択].企業CD = 入出荷予定伝票HF.企業CD AND 
			                     	[M_店舗仕入先選択].店舗CD = 入出荷予定伝票HF.店舗CD AND 
			                      	[M_店舗仕入先選択].仕入先CD = 入出荷予定伝票HF.仕入先CD)
					  LEFT JOIN  (SELECT 企業CD,店舗CD,確定日時
							FROM H_発注確定管理F
							WHERE 発注日 = @vcrHattyuubi
							AND 企業CD = @intSelectKigyoCd
							) AS 発注確定管理F
		 			  ON M_店舗仕入先選択.店舗CD = 発注確定管理F.店舗CD
			WHERE           M_店舗仕入先選択.仕入先CD = @intGyousyaCd
					 AND M_店舗仕入先選択.企業CD = @intSelectKigyoCd
					 AND (M_仕入先営業所設定.企業CD IS NULL or M_仕入先営業所設定.chk_Cd=0)
			GROUP BY     [M_店舗仕入先選択].店舗CD, 店舗M.店舗名称, 
			                     発注確定管理F.確定日時
			ORDER BY     [M_店舗仕入先選択].店舗CD
		END
	ELSE
		BEGIN
			SELECT          [M_店舗仕入先選択].店舗CD AS 店舗CD
					 ,店舗M.店舗名称 AS 店舗名称
			                     ,COUNT(発注確定管理F.店舗CD) AS 受注状況
					 ,ISNULL(SUM(入出荷予定伝票HF.合計明細件数),0) AS 明細件数計 
			                     ,ISNULL(SUM(入出荷予定伝票HF.合計伝票合計金額),0) AS 伝票金額計
			                     ,発注確定管理F.確定日時 AS 最終発注時間
			FROM            ((([M_店舗仕入先選択]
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
			                      	[M_店舗仕入先選択].仕入先CD = [M_仕入先営業所設定].仕入先CD)
					  INNER JOIN (SELECT 店舗CD,店舗名称,企業CD
							FROM M_店舗
                                       				WHERE  企業CD=  @intSelectKigyoCd
 							) AS 店舗M
					  ON M_店舗仕入先選択.店舗CD =店舗M.店舗CD) 
					  LEFT JOIN
			                          (SELECT 企業CD, 店舗CD, 仕入先CD, 
							SUM(明細件数) AS 合計明細件数,
							SUM(伝票合計金額) AS 合計伝票合計金額
			                           FROM     S_入出荷予定伝票HF
			                           WHERE   仕入日 = @vcrHattyuubi
								  		 AND   発注日 <> '' AND 発注日 is Not Null
										 AND   仕入先営業所CD = @intEigyosyoCd
							AND 企業CD = @intSelectKigyoCd
                           GROUP BY 企業CD, 店舗CD, 仕入先CD) AS 入出荷予定伝票HF
					  ON 
			                      	[M_店舗仕入先選択].企業CD = 入出荷予定伝票HF.企業CD AND 
			                     	[M_店舗仕入先選択].店舗CD = 入出荷予定伝票HF.店舗CD AND 
			                      	[M_店舗仕入先選択].仕入先CD = 入出荷予定伝票HF.仕入先CD)
					  LEFT JOIN  (SELECT 企業CD,店舗CD,確定日時
							FROM H_発注確定管理F
							WHERE 発注日 = @vcrHattyuubi
							AND 企業CD = @intSelectKigyoCd
							) AS 発注確定管理F
		 			  ON M_店舗仕入先選択.店舗CD = 発注確定管理F.店舗CD
			WHERE           M_店舗仕入先選択.仕入先CD = @intGyousyaCd
					 AND M_店舗仕入先選択.企業CD = @intSelectKigyoCd
					 AND (M_仕入先営業所設定.営業所CD = @intEigyosyoCd or M_仕入先営業所設定.chk_Cd=0)
			GROUP BY     [M_店舗仕入先選択].店舗CD, 店舗M.店舗名称, 
			                     発注確定管理F.確定日時
			ORDER BY     [M_店舗仕入先選択].店舗CD
		END	
END






GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

