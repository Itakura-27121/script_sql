--*************************************************************
--****** ┐I┐u┐W┐F┐N┐g : ┐r┐┘│[ [toho].[VS_■└▐Ц⌠`∙[_∙т∙iо╡е╫]
--******	│║VS_■└▐Ц⌠`∙[┌л⌠`∙[▀Ф∙╙=1┌л⌠`∙[┌л░■≈й│E▀Ю┼z┌По╡е╫┌и┌╥┌И
--****** 
--****** █X░V≈ ≈П │@│@: 2012/05/16 ░V▀K█Л░╛ by █┌√ь
--****** 
--*************************************************************
if exists (select * from sysobjects where id = object_id('VS_■└▐Ц⌠`∙[_∙т∙iо╡е╫') and sysstat & 0xf = 2)
	drop view VS_■└▐Ц⌠`∙[_∙т∙iо╡е╫
GO

CREATE VIEW VS_■└▐Ц⌠`∙[_∙т∙iо╡е╫

AS

SELECT 
	S_■└▐Ц⌠`∙[HF.┼И▀фCD,
	M_┼И▀ф.┼И▀ф≈╙▐л, 
	S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├,
	S_■└▐Ц⌠`∙[HF.▄Ё┼И▀ф⌠`∙[■т█├,
	S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┼И▀ф⌠`∙[■т█├,
	S_■└▐Ц⌠`∙[HF.⌠X∙эCD,
	M_⌠X∙э.⌠X∙э√╪▐л,
	S_■└▐Ц⌠`∙[HF.∙■√ЕCD,
	M_∙■√Е.∙■√Е√╪▐л, 
	S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD, 
	S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD ┴c▀ф▐┼CD, 
	M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼√╪▐л, 
	S_■└▐Ц⌠`∙[HF.┴х√зCD, 
	M_┴х√з.┴х√з√╪▐л, 
	S_■└▐Ц⌠`∙[HF.■╜▓█⌠З, 
	S_■└▐Ц⌠`∙[HF.▐o┴в⌠З,
	S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З,
	S_■└▐Ц⌠`∙[HF.▄÷∙i▀Ф∙╙,
	S_■└▐Ц⌠`∙[HF.⌠`∙[▀Ф∙╙,
	S_■└▐Ц⌠`∙[HF.▌x∙╔▀Ф∙╙,
	CASE WHEN S_■└▐Ц⌠`∙[HF.⌠`∙[▀Ф∙╙ = 1 THEN S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z * -1 ELSE S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[█┤▄v▀Ю┼z END ⌠X∙э⌠`∙[█┤▄v▀Ю┼z,
	CASE WHEN S_■└▐Ц⌠`∙[HF.⌠`∙[▀Ф∙╙ = 1 THEN S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▒н▐ш▀Ю┼z * -1 ELSE S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▒н▐ш▀Ю┼z END ⌠X∙э⌠`∙[┼O░е▒н▐ш▀Ю┼z,
	CASE WHEN S_■└▐Ц⌠`∙[HF.⌠`∙[▀Ф∙╙ = 1 THEN S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z * -1 ELSE S_■└▐Ц⌠`∙[HF.⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z END ⌠X∙э⌠`∙[┼O░е▐а■О░е▀Ю┼z,
	CASE WHEN S_■└▐Ц⌠`∙[HF.⌠`∙[▀Ф∙╙ = 1 THEN S_■└▐Ц⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z * -1 ELSE S_■└▐Ц⌠`∙[HF.⌠`∙[█┤▄v▀Ю┼z END ⌠`∙[█┤▄v▀Ю┼z,
	CASE WHEN S_■└▐Ц⌠`∙[HF.⌠`∙[▀Ф∙╙ = 1 THEN S_■└▐Ц⌠`∙[HF.⌠`∙[┼O░е▒н▐ш▀Ю┼z * -1 ELSE S_■└▐Ц⌠`∙[HF.⌠`∙[┼O░е▒н▐ш▀Ю┼z END ⌠`∙[┼O░е▒н▐ш▀Ю┼z,
	CASE WHEN S_■└▐Ц⌠`∙[HF.⌠`∙[▀Ф∙╙ = 1 THEN S_■└▐Ц⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z * -1 ELSE S_■└▐Ц⌠`∙[HF.⌠`∙[┼O░е▐а■О░е▀Ю┼z END ⌠`∙[┼O░е▐а■О░е▀Ю┼z,
	S_■└▐Ц⌠`∙[HF.┼m▓Х⌠З▌·,
	S_■└▐Ц⌠`∙[HF.⌠`∙[■╜█s▀Ф∙╙,
	S_■└▐Ц⌠`∙[MF.█s■т█├,
	S_■└▐Ц⌠`∙[MF.┼И▀ф░H█чCD,
	S_■└▐Ц⌠`∙[MF.▀ф▌р░H█чCD,
	M_▀ф▌р┼И▀ф░H█ч.▀ф▌р░H█ч√╪▐л, 
	CASE WHEN S_■└▐Ц⌠`∙[HF.⌠`∙[▀Ф∙╙ = 1 THEN S_■└▐Ц⌠`∙[MF.■╜▓█░■≈й * -1 ELSE S_■└▐Ц⌠`∙[MF.■╜▓█░■≈й END ■╜▓█░■≈й,
	CASE WHEN S_■└▐Ц⌠`∙[HF.⌠`∙[▀Ф∙╙ = 1 THEN S_■└▐Ц⌠`∙[MF.▐o┴в░■≈й * -1 ELSE S_■└▐Ц⌠`∙[MF.▐o┴в░■≈й END ▐o┴в░■≈й,
	CASE WHEN S_■└▐Ц⌠`∙[HF.⌠`∙[▀Ф∙╙ = 1 THEN S_■└▐Ц⌠`∙[MF.■└▐Ц░■≈й * -1 ELSE S_■└▐Ц⌠`∙[MF.■└▐Ц░■≈й END ■└▐Ц░■≈й,
	S_■└▐Ц⌠`∙[MF.⌠X∙э■└▐Ц▓P┴©,
	CASE WHEN S_■└▐Ц⌠`∙[HF.⌠`∙[▀Ф∙╙ = 1 THEN S_■└▐Ц⌠`∙[MF.⌠X∙э■└▐Ц▀Ю┼z * -1 ELSE S_■└▐Ц⌠`∙[MF.⌠X∙э■└▐Ц▀Ю┼z END ⌠X∙э■└▐Ц▀Ю┼z,
	S_■└▐Ц⌠`∙[MF.■└▐Ц▓P┴©,
	CASE WHEN S_■└▐Ц⌠`∙[HF.⌠`∙[▀Ф∙╙ = 1 THEN S_■└▐Ц⌠`∙[MF.■└▐Ц▀Ю┼z * -1 ELSE S_■└▐Ц⌠`∙[MF.■└▐Ц▀Ю┼z END ■└▐Ц▀Ю┼z
FROM (((((((S_■└▐Ц⌠`∙[HF LEFT JOIN S_■└▐Ц⌠`∙[MF
ON 	S_■└▐Ц⌠`∙[HF.┼И▀фCD=S_■└▐Ц⌠`∙[MF.┼И▀фCD 
AND S_■└▐Ц⌠`∙[HF.┼И▀ф⌠`∙[■т█├=S_■└▐Ц⌠`∙[MF.┼И▀ф⌠`∙[■т█├)
LEFT JOIN M_⌠X∙э ON S_■└▐Ц⌠`∙[HF.┼И▀фCD = M_⌠X∙э.┼И▀фCD 
	AND   S_■└▐Ц⌠`∙[HF.⌠X∙эCD = M_⌠X∙э.⌠X∙эCD)
LEFT JOIN M_∙■√Е ON S_■└▐Ц⌠`∙[HF.┼И▀фCD = M_∙■√Е.┼И▀фCD 
	AND   S_■└▐Ц⌠`∙[HF.⌠X∙эCD = M_∙■√Е.⌠X∙эCD
	AND   S_■└▐Ц⌠`∙[HF.∙■√ЕCD = M_∙■√Е.∙■√ЕCD)
LEFT JOIN M_┼И▀ф ON S_■└▐Ц⌠`∙[HF.┼И▀фCD = M_┼И▀ф.┼И▀фCD)
LEFT JOIN M_▌d⌠Э░Ф┴c▀ф▐┼ ON S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD = M_▌d⌠Э░Ф┴c▀ф▐┼.▌d⌠Э░ФCD 
	AND   S_■└▐Ц⌠`∙[HF.▌d⌠Э░Ф┴c▀ф▐┼CD = M_▌d⌠Э░Ф┴c▀ф▐┼.┴c▀ф▐┼CD)
LEFT JOIN M_┴х√з ON S_■└▐Ц⌠`∙[HF.┼И▀фCD = M_┴х√з.┼И▀фCD 
	AND   S_■└▐Ц⌠`∙[HF.┴х√зCD = M_┴х√з.┴х√зCD)
LEFT JOIN M_┼И▀ф░H█ч ON S_■└▐Ц⌠`∙[MF.┼И▀фCD= M_┼И▀ф░H█ч.┼И▀фCD 
	AND   S_■└▐Ц⌠`∙[MF.┼И▀фCD = M_┼И▀ф░H█ч.┼И▀фCD
	AND   S_■└▐Ц⌠`∙[MF.┼И▀ф░H█чCD = M_┼И▀ф░H█ч.┼И▀ф░H█чCD
left join M_░H█ч⌠X∙э▓P┴© on
	S_■└▐Ц⌠`∙[MF.┼И▀фCD = M_░H█ч⌠X∙э▓P┴©.┼И▀фCD
	and S_■└▐Ц⌠`∙[MF.┼И▀ф░H█чCD = M_░H█ч⌠X∙э▓P┴©.┼И▀ф░H█чCD
	and S_■└▐Ц⌠`∙[HF.⌠X∙эCD = M_░H█ч⌠X∙э▓P┴©.⌠X∙эCD
left join M_░H█ч▓n▀Ф▓P┴© on
	S_■└▐Ц⌠`∙[MF.┼И▀фCD = M_░H█ч▓n▀Ф▓P┴©.┼И▀фCD
	and S_■└▐Ц⌠`∙[MF.┼И▀ф░H█чCD = M_░H█ч▓n▀Ф▓P┴©.┼И▀ф░H█чCD
	and M_⌠X∙э.▓n▀ФCD = M_░H█ч▓n▀Ф▓P┴©.▓n▀ФCD
LEFT JOIN M_▀ф▌р┼И▀ф░H█ч ON 
	case when M_░H█ч⌠X∙э▓P┴©.░V▌d⌠Э░Ф┼J▌n⌠З is not null then
		case when S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З <= M_░H█ч⌠X∙э▓P┴©.░V▌d⌠Э░Ф┼J▌n⌠З then
			M_░H█ч⌠X∙э▓P┴©.▀▄░H█чID else M_░H█ч⌠X∙э▓P┴©.░V░H█чID end
	else
		case when M_░H█ч▓n▀Ф▓P┴©.░V▌d⌠Э░Ф┼J▌n⌠З is not null then
			case when S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З <= M_░H█ч▓n▀Ф▓P┴©.░V▌d⌠Э░Ф┼J▌n⌠З then
				M_░H█ч▓n▀Ф▓P┴©.▀▄░H█чID else M_░H█ч▓n▀Ф▓P┴©.░V░H█чID end
		else
			case when S_■└▐Ц⌠`∙[HF.■└▐Ц⌠З <= M_┼И▀ф░H█ч.░V▌d⌠Э░Ф┼J▌n⌠З then
				M_┼И▀ф░H█ч.▀▄░H█чID else M_┼И▀ф░H█ч.░V░H█чID end end end = M_▀ф▌р┼И▀ф░H█ч.░H█чID
	AND S_■└▐Ц⌠`∙[HF.▌d⌠Э░ФCD=M_▀ф▌р┼И▀ф░H█ч.▀ф▌рCD)
GO



