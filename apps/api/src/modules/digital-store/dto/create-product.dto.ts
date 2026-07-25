import { IsEnum, IsInt, IsNotEmpty, IsOptional, IsString, IsUrl, Min } from 'class-validator';

export enum ProductType {
  BOOK = 'book',
  SERMON = 'sermon',
  TEMPLATE = 'template',
  COURSE_BUNDLE = 'course_bundle',
}

export class CreateProductDto {
  @IsString()
  @IsNotEmpty()
  title: string;

  @IsString()
  @IsOptional()
  description?: string;

  @IsEnum(ProductType)
  productType: ProductType;

  @IsInt()
  @Min(0)
  priceCents: number;

  @IsString()
  @IsNotEmpty()
  r2FileKey: string;

  @IsUrl()
  @IsOptional()
  thumbnailUrl?: string;
}
