module Icoms
  class Request
    attr_accessor :environment, :key, :userid, :password, :macro

    def initialize(attributes)
      @environment = attributes[:environment]
      @key = attributes[:key]
      @userid = attributes[:userid]
      @password = attributes[:password]
      if attributes.has_key?(:macro)
        @macro = Macro.new(*attributes.delete(:macro))
      end
    end

    def to_xml(options = {})
      options[:indent] ||= 2
      xml = options[:builder] ||= Builder::XmlMarkup.new(:indent => options[:indent])
      xml.instruct! unless options[:skip_instruct]
      xml.ICOMS(:ENVIRONMENT => self.environment,
                :KEY => self.key,
                :USERID => self.userid,
                :PASSWORD => self.password) {
        self.macro.to_xml(options.merge!(:dasherize => false, :skip_instruct => true))
      }
    end
  end

  # Macros and Inlines are both just containers for Inlines with attributes.
  class InlineContainer
    attr_accessor :element, :attributes, :inlines
    def initialize(element, attributes = {})
      @element = element
      @attributes = attributes || {}
      @inlines = []

      if att_inlines = self.attributes.delete(:inlines)
        att_inlines.to_a.each do |inline|
          @inlines << Inline.new(*inline)
        end
      end
    end

    def to_xml(options = {})
      options[:indent] ||= 2
      xml = options[:builder] ||= Builder::XmlMarkup.new(:indent => options[:indent])
      xml.instruct! unless options[:skip_instruct]
      if self.inlines.empty?
        xml.tag!(self.element, self.attributes)
      else
        xml.tag!(self.element, self.attributes) {
          self.inlines.each do |inline|
            inline.to_xml(options.merge!(:dasherize => false, :skip_instruct => true))
          end
        }
      end
    end
  end

  class Macro < InlineContainer
  end

  class Inline < InlineContainer
  end

end
