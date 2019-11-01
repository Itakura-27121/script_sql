if exists (select * from dbo.sysobjects where id = object_id(N'[dbo].[PU_売掛明細照会]') and OBJECTPROPERTY(id, N'IsProcedure') = 1)
drop procedure [dbo].[PU_売掛明細照会]
GO


SET QUOTED_IDENTIFIER ON 
GO
SET ANSI_NULLS ON 
GO


/*☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆*/
/*   関数名	  : PU_売掛明細照会						              	            */
/*   版数	  : 004								              	            */
/*   機能概要	  : 売掛明細照会(GUF020)の表示	     	                                  	            */
/*   引数         : @agintKigyoCd int		          (IN):企業コード		              		  */
/*		    @agintDenpyoNo int		(IN):伝票番号   	              		  */
/*   戻り値	  : 無し								              		  */
/*   備考									              		  */
/*   更新履歴  : 2001/02/19		Ver001	by 林田	              		  */
/*		   2001/03/27		Ver002	by 山本	    			  */	
/*		   2001/04/03		Ver003	by 藤田	    			  */	
/*		   	企業食材名称・規格・発注入数をVM_企業店舗食材から取得するように変更  */
/*		   : 2001/04/13     Ver003  by 林田　返品処理のため抽出項目に伝票区分を追加  */
/*		   : 2001/04/19     Ver004  by 林田　単位名称にも新旧を判断するように変更　　　  */
/*		   : 2002/04/04     Ver005  by 宮城　発注単位から単価単位に修正	    　　　  */
/*		   : 2002/12/05     Rev 1.0.2   by 山村　業者食材CDはﾄﾗﾝｻﾞｸｼｮﾝﾌｧｲﾙから表示するように修正(AP対応)  */
/*☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆☆*/

CREATE  PROCEDURE PU_売掛明細照会
	@agintKigyoCd int,
	@agintDenpyoNo int

AS

SELECT DISTINCT

				S_売上伝票MF.業者食材CD 
				,CASE WHEN VM_企業店舗食材.新仕入先開始日 > S_売上伝票HF.売上日 THEN VM_企業店舗食材.業者食材名称 ELSE VM_企業店舗食材.新業者食材名称 END
				,CASE WHEN VM_企業店舗食材.新仕入先開始日 > S_売上伝票HF.売上日 THEN VM_企業店舗食材.規格 ELSE VM_企業店舗食材.新規格 END
				,CASE WHEN VM_企業店舗食材.新仕入先開始日 > S_売上伝票HF.売上日 THEN VM_企業店舗食材.発注入数 ELSE VM_企業店舗食材.新発注入数 END
				,S_売上伝票MF.売上数量
				,S_仕入伝票MF.仕入数量
				,M_単位.単位名称
				,S_売上伝票MF.売上単価
				,S_仕入伝票MF.仕入単価
				,S_売上伝票MF.売上金額
				,S_仕入伝票MF.仕入金額
				,S_売上伝票MF.行番号
				,S_売上伝票MF.企業伝票番号
				,S_売上伝票HF.伝票区分
				,S_仕入伝票MF.行番号

FROM 				(((VM_企業店舗食材
		RIGHT JOIN S_売上伝票MF ON
				(VM_企業店舗食材.企業CD = S_売上伝票MF.企業CD) AND
				(VM_企業店舗食材.企業食材CD = S_売上伝票MF.企業食材CD)) 
		INNER JOIN S_売上伝票HF ON
				(S_売上伝票HF.企業CD = S_売上伝票MF.企業CD) AND
				(S_売上伝票HF.店舗CD = VM_企業店舗食材.店舗CD) AND
				(S_売上伝票HF.企業伝票番号 = S_売上伝票MF.企業伝票番号))
		LEFT JOIN S_仕入伝票MF ON
				(S_売上伝票MF.企業CD = S_仕入伝票MF.企業CD) AND
				(S_売上伝票MF.企業伝票番号 = S_仕入伝票MF.企業伝票番号) AND
				(S_売上伝票MF.行番号 = S_仕入伝票MF.行番号)) 
		LEFT JOIN M_単位 ON
				(CASE
					WHEN  VM_企業店舗食材.新仕入先開始日 > S_売上伝票HF.売上日 THEN
						VM_企業店舗食材.単価単位
					ELSE 	VM_企業店舗食材.新単価単位 
				END) = M_単位.単位CD
WHERE	((S_売上伝票MF.企業CD=@agintKigyoCd ) AND
		 (S_売上伝票MF.企業伝票番号=@agintDenpyoNo ))


UNION 

SELECT DISTINCT 
				S_仕入伝票MF.業者食材CD 
				,CASE WHEN VM_企業店舗食材.新仕入先開始日 > S_仕入伝票HF.精算仕入日 THEN VM_企業店舗食材.業者食材名称 ELSE VM_企業店舗食材.新業者食材名称 END
				,CASE WHEN VM_企業店舗食材.新仕入先開始日 > S_仕入伝票HF.精算仕入日 THEN VM_企業店舗食材.規格 ELSE VM_企業店舗食材.新規格 END
				,CASE WHEN VM_企業店舗食材.新仕入先開始日 > S_仕入伝票HF.精算仕入日 THEN VM_企業店舗食材.発注入数 ELSE VM_企業店舗食材.新発注入数 END
				,S_売上伝票MF.売上数量
				,S_仕入伝票MF.仕入数量
				,M_単位.単位名称
				,S_売上伝票MF.売上単価
				,S_仕入伝票MF.仕入単価
				,S_売上伝票MF.売上金額
				,S_仕入伝票MF.仕入金額
				,S_売上伝票MF.行番号
				,S_仕入伝票MF.企業伝票番号
				,S_仕入伝票HF.伝票区分
				,S_仕入伝票MF.行番号

FROM 				(((VM_企業店舗食材 
		RIGHT JOIN S_仕入伝票MF ON
				(VM_企業店舗食材.企業CD = S_仕入伝票MF.企業CD) AND
				(VM_企業店舗食材.企業食材CD = S_仕入伝票MF.企業食材CD))
		INNER JOIN S_仕入伝票HF ON
				(S_仕入伝票HF.企業CD = S_仕入伝票MF.企業CD) AND
				(S_仕入伝票HF.店舗CD = VM_企業店舗食材.店舗CD) AND
				(S_仕入伝票HF.企業伝票番号 = S_仕入伝票MF.企業伝票番号))
		LEFT JOIN S_売上伝票MF ON
				(S_仕入伝票MF.企業CD = S_売上伝票MF.企業CD) AND
				(S_仕入伝票MF.企業伝票番号 = S_売上伝票MF.企業伝票番号) AND
				(S_仕入伝票MF.行番号 = S_売上伝票MF.行番号)) 
		LEFT JOIN M_単位 ON
				(CASE
					WHEN  VM_企業店舗食材.新仕入先開始日 > S_仕入伝票HF.精算仕入日 THEN
						VM_企業店舗食材.単価単位
					ELSE 	VM_企業店舗食材.新単価単位 
				END) = M_単位.単位CD

WHERE	((S_仕入伝票MF.企業CD=@agintKigyoCd ) AND
		 (S_仕入伝票MF.企業伝票番号=@agintDenpyoNo ))

				    
ORDER BY 			 S_売上伝票MF.行番号,S_仕入伝票MF.行番号




GO
SET QUOTED_IDENTIFIER OFF 
GO
SET ANSI_NULLS ON 
GO

