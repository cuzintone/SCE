/*
$Id: is_drdos.c 1.1 2001/08/13 16:05:27 tony Exp tony $

IS_DRDOS.C
Andrew Schulman, January 1993
With changes by John (Frotz) Fa'atuai of Novell, February 
1993
From "Undocumented DOS", 2nd edition (Addison-Wesley, 1993)

To link with other programs:  bcc -c is_drdos.c
To make standalone test:      bcc -DSTANDALONE is_drdos.c
*/

#include <stdlib.h>
#include <stdio.h>
#include <dos.h>

typedef unsigned short WORD;

/* EDC = European Development Centre, Novell Digital Research
   Systems Group, Hungerford, England */
WORD EDC_product_codes(WORD api_function)
{
    _asm mov ax, api_function
    _asm stc                    /* set carry flag */
    _asm int 21h
    _asm jc no_drdos            /* carry set -- function not supported */
    _asm cmp ax, api_function
    _asm je no_drdos            /* AX unchanged -- function not supported */
have_drdos:
    _asm jmp short done         /* carry clear and AX changed */
no_drdos:
    _asm xor ax, ax             /* not supported, return AX=0 */
done:;
    /* return value in AX */
}

WORD is_drdos(void)
{
    WORD product_code;
    
    /* Try the single-user API call */
    if ((product_code = EDC_product_codes(0x4452)) != 0)
        return product_code;
    
    /* Try the multi-user API call */
    if ((product_code = EDC_product_codes(0x4451)) != 0)
        return product_code;
    
#if 1
    /* The following seems like a bad idea, because the documented
       calls already go up to AX=4411h (Query IOCTL Device)! */
#else
    /* Try an _old_and_obsolete_ single-user API call */
    if ((product_code = EDC_product_codes(0x4412)) != 0)
        return product_code;
#endif
    
    /* still here:  definitely no DR DOS! */
    return 0;
}

#ifdef STANDALONE
main()
{
    WORD EDC_product;

    if ((EDC_product = is_drdos()) == 0)
        printf("Single- or Multi-user DR DOS not running\n");
    else
    {
        switch (EDC_product)
        {
            case 0x1060: printf("DOS Plus"); break;
            case 0x1063: printf("DR DOS 3.41"); break;
            case 0x1064: printf("DR DOS 3.42"); break;
            case 0x1065: printf("DR DOS 5.0"); break;
            case 0x1067: printf("DR DOS 6.0"); break;
            case 0x1070: printf("DR DOS PalmDOS"); break;
            case 0x1071: printf("DR DOS 6.0 March 1993 update"); break;
            case 0x1072: printf("Novell DOS 7.0"); break;

            case 0x1432: printf("Concurrent PC-DOS 3.2"); break;
            case 0x1441: printf("Concurrent DOS 4.1"); break;
            case 0x1450: printf("Concurrent DOS/XM 5.0 or "
                                "Concurrent DOS/386 1.1");
                            break;
            case 0x1460: printf("Concurrent DOS/XM 6.0 or "
                                "Concurrent DOS/386 2.0");
                            break;
            case 0x1462: printf("Concurrent DOS/XM 6.2 or "
                                "Concurrent DOS/386 3.0");
                            break;
            case 0x1466: printf("DR Multiuser DOS 5.1"); break;
            case 0x1467: printf("Concurrent DOS 5.1"); break;
            default:     printf("Unknown DR DOS version"); break;
        }

        printf(" (BDOS %04Xh)\n", EDC_product);
        printf("Providing DOS interface %u.%02u\n", _osmajor, _osminor);
    } 

    return (EDC_product);
}
#endif
